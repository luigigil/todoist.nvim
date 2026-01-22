local M = {}

local config = require("todoist.config")
local commands = require("todoist.commands")
local cli = require("todoist.cli")
local state = require("todoist.state")
local picker = require("todoist.telescope.picker")

local function check_dependencies()
  if vim.fn.executable("todoist") ~= 1 then
    vim.notify("todoist CLI not found. Please install it first.", vim.log.levels.ERROR)
    return false
  end

  local has_telescope, _ = pcall(require, "telescope")
  if not has_telescope then
    vim.notify("telescope.nvim is required for todoist.nvim", vim.log.levels.ERROR)
    return false
  end

  local has_plenary, _ = pcall(require, "plenary")
  if not has_plenary then
    vim.notify("plenary.nvim is required for todoist.nvim", vim.log.levels.ERROR)
    return false
  end

  return true
end

function M.setup(user_config)
  config.setup(user_config or {})

  if not check_dependencies() then
    return
  end

  commands.setup()

  if config.get().sync_on_load then
    cli.sync(function(success)
      if success then
        cli.list(nil, function(list_success, lines, error_msg)
          if not list_success then
            vim.notify("Failed to list tasks: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
            return
          end
          local tasks = state.parse_csv_lines(lines)
          state.set_tasks(tasks)
          vim.notify("Todoist synced", vim.log.levels.INFO)
        end)
      end
    end)
  end
end

function M.list(filter)
  cli.list(filter, function(success, lines, error_msg)
    if not success then
      vim.notify("Failed to list tasks: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
      return
    end
    local tasks = state.parse_csv_lines(lines)
    state.set_tasks(tasks)
    picker.task_picker()
  end)
end

function M.add(task)
  cli.add(task, function(success)
    if success then
      vim.notify("Task added", vim.log.levels.INFO)
    end
  end)
end

function M.sync()
  cli.sync(function(success)
    if success then
      cli.list(nil, function(list_success, lines, error_msg)
        if not list_success then
          vim.notify("Failed to list tasks: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
          return
        end
        local tasks = state.parse_csv_lines(lines)
        state.set_tasks(tasks)
        vim.notify("Todoist synced", vim.log.levels.INFO)
      end)
    end
  end)
end

return M
