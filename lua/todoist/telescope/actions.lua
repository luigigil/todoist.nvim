local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local cli = require("todoist.cli")
local state = require("todoist.state")

local M = {}

---Complete the selected task
---@param prompt_bufnr number
function M.complete_task(prompt_bufnr)
  local entry = action_state.get_selected_entry()
  if not entry then
    vim.notify("No task selected", vim.log.levels.WARN)
    return
  end

  local task = entry.value
  vim.ui.select({ "Yes", "No" }, {
    prompt = "Complete task: " .. task.content .. "?",
  }, function(choice)
    if choice ~= "Yes" then
      return
    end

    cli.complete(task.id, function(success, err)
      if not success then
        vim.notify("Failed to complete task: " .. (err or "unknown error"), vim.log.levels.ERROR)
        return
      end

      state.remove_task(task.id)
      local picker = action_state.get_current_picker(prompt_bufnr)
      if picker then
        picker:refresh(picker.finder, { reset_prompt = false })
      end
      vim.notify("Task completed: " .. task.content, vim.log.levels.INFO)
    end)
  end)
end

---Delete the selected task
---@param prompt_bufnr number
function M.delete_task(prompt_bufnr)
  local entry = action_state.get_selected_entry()
  if not entry then
    vim.notify("No task selected", vim.log.levels.WARN)
    return
  end

  local task = entry.value
  vim.ui.select({ "Yes", "No" }, {
    prompt = "Delete task: " .. task.content .. "?",
  }, function(choice)
    if choice ~= "Yes" then
      return
    end

    cli.delete(task.id, function(success, err)
      if not success then
        vim.notify("Failed to delete task: " .. (err or "unknown error"), vim.log.levels.ERROR)
        return
      end

      state.remove_task(task.id)
      local picker = action_state.get_current_picker(prompt_bufnr)
      if picker then
        picker:refresh(picker.finder, { reset_prompt = false })
      end
      vim.notify("Task deleted: " .. task.content, vim.log.levels.INFO)
    end)
  end)
end

---Edit task content
---@param prompt_bufnr number
function M.edit_task(prompt_bufnr)
  local entry = action_state.get_selected_entry()
  if not entry then
    vim.notify("No task selected", vim.log.levels.WARN)
    return
  end

  local task = entry.value
  vim.ui.input({
    prompt = "Edit task: ",
    default = task.content,
  }, function(new_content)
    if not new_content or new_content == "" or new_content == task.content then
      return
    end

    cli.edit(task.id, new_content, function(success, err)
      if not success then
        vim.notify("Failed to edit task: " .. (err or "unknown error"), vim.log.levels.ERROR)
        return
      end

      -- Remove old task from state (new task has different ID)
      state.remove_task(task.id)

      -- Refresh picker to get the new task from server
      local filter = state.get_current_filter()
      cli.list(filter, function(list_success, lines, list_err)
        if not list_success then
          vim.notify("Task updated but failed to refresh: " .. (list_err or "unknown error"), vim.log.levels.WARN)
          return
        end

        local tasks = state.parse_csv_lines(lines)
        state.set_tasks(tasks)

        vim.schedule(function()
          local picker = action_state.get_current_picker(prompt_bufnr)
          if picker then
            picker:refresh(picker.finder, { reset_prompt = false })
          end
          vim.notify("Task updated", vim.log.levels.INFO)
        end)
      end)
    end)
  end)
end

---Show task details in floating window
---@param prompt_bufnr number
function M.show_details(prompt_bufnr)
  local entry = action_state.get_selected_entry()
  if not entry then
    vim.notify("No task selected", vim.log.levels.WARN)
    return
  end

  local task = entry.value
  actions.close(prompt_bufnr)

  local lines = {
    "Task Details",
    string.rep("-", 40),
    "",
    "Content: " .. (task.content or ""),
    "ID: " .. (task.id or ""),
    "Priority: " .. (task.priority or ""),
    "Due: " .. (task.due_date or "none"),
    "Project: " .. (task.project or ""),
    "Labels: " .. (task.labels ~= "" and task.labels or "none"),
  }

  local width = 50
  local height = #lines
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
  vim.api.nvim_set_option_value("bufhidden", "wipe", { buf = buf })

  local win_opts = {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
    border = "rounded",
    title = " Task Details ",
    title_pos = "center",
  }

  local win = vim.api.nvim_open_win(buf, true, win_opts)

  vim.keymap.set("n", "q", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, nowait = true })

  vim.keymap.set("n", "<Esc>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, nowait = true })
end

---Refresh the task list
---@param prompt_bufnr number
function M.refresh(prompt_bufnr)
  local picker = action_state.get_current_picker(prompt_bufnr)
  if not picker then
    return
  end

  local filter = state.get_current_filter()

  cli.list(filter, function(success, lines, error_msg)
    if not success then
      vim.notify("Failed to refresh tasks: " .. (error_msg or "unknown error"), vim.log.levels.ERROR)
      return
    end

    local tasks = state.parse_csv_lines(lines)
    state.set_tasks(tasks)

    vim.schedule(function()
      picker:refresh(picker.finder, { reset_prompt = false })
      vim.notify("Tasks refreshed", vim.log.levels.INFO)
    end)
  end)
end

return M
