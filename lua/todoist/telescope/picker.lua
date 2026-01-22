local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")

local previewer = require("todoist.telescope.previewer")
local todoist_actions = require("todoist.telescope.actions")
local state = require("todoist.state")
local config = require("todoist.config")

local M = {}

local priority_icons = {
  [1] = "🔴",
  [2] = "🟠",
  [3] = "🟡",
  [4] = "⚪",
}

local function format_task_display(task)
  local icon = priority_icons[task.priority] or "⚪"
  local content = task.content or ""
  local project = task.project or ""
  local due = task.due_date or ""

  return string.format("[%s] %s | %s | %s", icon, content, project, due)
end

function M.create_finder()
  local tasks = state.get_tasks()

  return finders.new_table({
    results = tasks,
    entry_maker = function(task)
      return {
        value = task,
        display = format_task_display(task),
        ordinal = task.content or "",
      }
    end,
  })
end

function M.task_picker(opts)
  opts = opts or {}

  local telescope_opts = config.get().telescope or {}
  opts = vim.tbl_deep_extend("force", telescope_opts, opts)

  return pickers.new(opts, {
    prompt_title = "Todoist Tasks",
    finder = M.create_finder(),
    sorter = conf.generic_sorter(opts),
    previewer = previewer.task_previewer(),
    attach_mappings = function(prompt_bufnr, map)
      actions.select_default:replace(function()
        todoist_actions.show_details(prompt_bufnr)
      end)

      map("i", "<C-x>", function()
        todoist_actions.complete_task(prompt_bufnr)
      end)

      map("n", "<C-x>", function()
        todoist_actions.complete_task(prompt_bufnr)
      end)

      map("i", "<C-d>", function()
        todoist_actions.delete_task(prompt_bufnr)
      end)

      map("n", "<C-d>", function()
        todoist_actions.delete_task(prompt_bufnr)
      end)

      map("i", "<C-e>", function()
        todoist_actions.edit_task(prompt_bufnr)
      end)

      map("n", "<C-e>", function()
        todoist_actions.edit_task(prompt_bufnr)
      end)

      map("i", "<C-r>", function()
        todoist_actions.refresh(prompt_bufnr)
      end)

      map("n", "<C-r>", function()
        todoist_actions.refresh(prompt_bufnr)
      end)

      return true
    end,
  }):find()
end

return M
