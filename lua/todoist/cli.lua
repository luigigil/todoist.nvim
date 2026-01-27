local Job = require("plenary.job")

local M = {}

--- Execute todoist sync command
---@param callback fun(success: boolean, error_msg: string|nil)
function M.sync(callback)
  Job:new({
    command = "todoist",
    args = { "sync" },
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val == 0 then
          callback(true, nil)
        else
          local stderr = table.concat(j:stderr_result(), "\n")
          callback(false, stderr ~= "" and stderr or "sync failed")
        end
      end)
    end,
  }):start()
end

--- Execute todoist list command with optional filter
---@param filter string|nil Optional filter string
---@param callback fun(success: boolean, lines: string[]|nil, error_msg: string|nil)
function M.list(filter, callback)
  local args = { "--csv", "list" }
  if filter and filter ~= "" then
    table.insert(args, "--filter")
    table.insert(args, filter)
  end

  Job:new({
    command = "todoist",
    args = args,
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val == 0 then
          callback(true, j:result(), nil)
        else
          local stderr = table.concat(j:stderr_result(), "\n")
          callback(false, nil, stderr ~= "" and stderr or "list failed")
        end
      end)
    end,
  }):start()
end

--- Add a task using quick add syntax
--- Uses vim.fn.system() instead of plenary.job for correct natural language parsing
---@param task_string string Task string with natural language
---@param callback fun(success: boolean, error_msg: string|nil)
function M.add(task_string, callback)
  local result = vim.fn.system({ "todoist", "quick", task_string })
  local success = vim.v.shell_error == 0
  if success then
    callback(true, nil)
  else
    callback(false, result ~= "" and vim.trim(result) or "add failed")
  end
end

--- Complete a task by ID
---@param id string Task ID
---@param callback fun(success: boolean, error_msg: string|nil)
function M.complete(id, callback)
  Job:new({
    command = "todoist",
    args = { "close", tostring(id) },
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val == 0 then
          callback(true, nil)
        else
          local stderr = table.concat(j:stderr_result(), "\n")
          callback(false, stderr ~= "" and stderr or "complete failed")
        end
      end)
    end,
  }):start()
end

--- Delete a task by ID
---@param id string Task ID
---@param callback fun(success: boolean, error_msg: string|nil)
function M.delete(id, callback)
  Job:new({
    command = "todoist",
    args = { "delete", tostring(id) },
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val == 0 then
          callback(true, nil)
        else
          local stderr = table.concat(j:stderr_result(), "\n")
          callback(false, stderr ~= "" and stderr or "delete failed")
        end
      end)
    end,
  }):start()
end

--- Edit a task's content by deleting and recreating with quick add
--- Uses vim.fn.system() for quick add to ensure correct natural language parsing
---@param id string Task ID
---@param new_content string New task content
---@param callback fun(success: boolean, error_msg: string|nil)
function M.edit(id, new_content, callback)
  -- First delete the task (async)
  Job:new({
    command = "todoist",
    args = { "delete", tostring(id) },
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val ~= 0 then
          local stderr = table.concat(j:stderr_result(), "\n")
          callback(false, stderr ~= "" and stderr or "delete failed")
          return
        end

        -- Delete succeeded, now create new task with quick add (sync for proper NL parsing)
        local result = vim.fn.system({ "todoist", "quick", new_content })
        if vim.v.shell_error ~= 0 then
          callback(false, result ~= "" and vim.trim(result) or "create failed (original task was deleted)")
          return
        end

        -- Sync to ensure server has latest data
        Job:new({
          command = "todoist",
          args = { "sync" },
          on_exit = function(_, sync_return)
            vim.schedule(function()
              callback(true, nil)
            end)
          end,
        }):start()
      end)
    end,
  }):start()
end

return M
