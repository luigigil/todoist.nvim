local previewers = require("telescope.previewers")

local M = {}

local priority_labels = {
  [1] = "Urgent",
  [2] = "High",
  [3] = "Medium",
  [4] = "Low",
}

local function format_priority(priority)
  return priority_labels[priority] or "Unknown"
end

M.task_previewer = function()
  return previewers.new_buffer_previewer({
    title = "Task Details",
    define_preview = function(self, entry, status)
      local task = entry.value
      local lines = {
        "Content:",
        "  " .. (task.content or ""),
        "",
        "Project:",
        "  " .. (task.project or "None"),
        "",
        "Priority:",
        "  " .. format_priority(task.priority),
        "",
        "Due Date:",
        "  " .. (task.due_date or "No due date"),
        "",
        "Labels:",
        "  " .. (task.labels ~= "" and task.labels or "None"),
      }
      vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
    end,
  })
end

return M
