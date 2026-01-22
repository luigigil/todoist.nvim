local cli = require("todoist.cli")
local state = require("todoist.state")
local config = require("todoist.config")
local picker = require("todoist.telescope.picker")

local M = {}

local subcommands = { "add", "list", "sync", "complete" }

local function handle_add(args)
  local task_string = table.concat(args, " ")
  if task_string == "" then
    vim.notify("Todoist: task string required", vim.log.levels.ERROR)
    return
  end
  cli.add(task_string, function(success, error_msg)
    if success then
      vim.notify("Task added: " .. task_string, vim.log.levels.INFO)
    else
      vim.notify("Failed to add task: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
    end
  end)
end

local function handle_list(args)
  local filter = table.concat(args, " ")
  state.set_current_filter(filter)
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

local function handle_sync()
  cli.sync(function(success, error_msg)
    if success then
      vim.notify("Todoist: sync complete", vim.log.levels.INFO)
    else
      vim.notify("Todoist: sync failed: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
    end
  end)
end

local function handle_complete(args)
  local id = args[1]
  if not id then
    vim.notify("Todoist: task id required", vim.log.levels.ERROR)
    return
  end
  cli.complete(id, function(success, error_msg)
    if success then
      vim.notify("Todoist: task completed", vim.log.levels.INFO)
    else
      vim.notify("Todoist: failed to complete task: " .. (error_msg or "unknown"), vim.log.levels.ERROR)
    end
  end)
end

local function todoist_command(opts)
  local args = opts.fargs
  local subcmd = args[1]
  local subcmd_args = vim.list_slice(args, 2)

  if subcmd == "add" then
    handle_add(subcmd_args)
  elseif subcmd == "list" then
    handle_list(subcmd_args)
  elseif subcmd == "sync" then
    handle_sync()
  elseif subcmd == "complete" then
    handle_complete(subcmd_args)
  else
    vim.notify("Todoist: unknown subcommand: " .. (subcmd or ""), vim.log.levels.ERROR)
  end
end

local function complete_todoist(arg_lead, cmd_line, cursor_pos)
  local args = vim.split(cmd_line, "%s+")
  if #args == 2 then
    return vim.tbl_filter(function(s)
      return vim.startswith(s, arg_lead)
    end, subcommands)
  elseif #args >= 3 and args[2] == "list" then
    local filters = config.get().filters or {}
    return vim.tbl_filter(function(s)
      return vim.startswith(s, arg_lead)
    end, filters)
  end
  return {}
end

function M.setup()
  vim.api.nvim_create_user_command("Todoist", todoist_command, {
    nargs = "+",
    complete = complete_todoist,
  })
end

return M
