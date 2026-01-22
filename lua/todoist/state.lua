local M = {}

-- In-memory cache of tasks keyed by task ID
local cache = {}

-- Current filter string
local current_filter = nil

--- Clear all cached tasks
function M.clear()
  cache = {}
end

--- Replace entire cache with new tasks
---@param tasks_table table Tasks keyed by ID
function M.set_tasks(tasks_table)
  cache = tasks_table or {}
end

--- Return all tasks as a list
---@return table List of tasks
function M.get_tasks()
  local tasks = {}
  for _, task in pairs(cache) do
    table.insert(tasks, task)
  end
  return tasks
end

--- Get single task by ID
---@param id string Task ID
---@return table|nil Task or nil if not found
function M.get_task(id)
  return cache[id]
end

--- Add or update a single task
---@param task table Task to add/update
function M.add_task(task)
  if task and task.id then
    cache[task.id] = task
  end
end

--- Remove a task from cache
---@param id string Task ID to remove
function M.remove_task(id)
  cache[id] = nil
end

--- Update a task's fields in cache
---@param id string Task ID to update
---@param updates table Table of fields to update (e.g., { content = "new content" })
function M.update_task(id, updates)
  local task = cache[id]
  if task and updates then
    for key, value in pairs(updates) do
      task[key] = value
    end
  end
end

--- Get the current filter string
---@return string|nil Current filter or nil if not set
function M.get_current_filter()
  return current_filter
end

--- Set the current filter string
---@param filter string|nil Filter string to set
function M.set_current_filter(filter)
  current_filter = filter
end

--- Parse a CSV line from todoist CLI into task table
--- CSV format: id,priority,due_date,project,labels,content
---@param line string CSV line
---@return table|nil Task table or nil if invalid
function M.parse_csv_line(line)
  if not line or line == "" then
    return nil
  end

  local fields = {}
  local field = ""
  local in_quotes = false

  for i = 1, #line do
    local char = line:sub(i, i)
    if char == '"' then
      in_quotes = not in_quotes
    elseif char == "," and not in_quotes then
      table.insert(fields, field)
      field = ""
    else
      field = field .. char
    end
  end
  table.insert(fields, field)

  local id = fields[1] or ""
  if id == "" or id:upper() == "ID" then
    return nil
  end

  return {
    id = id,
    priority = tonumber(fields[2]) or 4,
    due_date = fields[3] or "",
    project = fields[4] or "",
    labels = fields[5] or "",
    content = fields[6] or "",
  }
end

--- Parse multiple CSV lines, skip header, return tasks table keyed by ID
---@param lines table List of CSV lines
---@return table Tasks keyed by ID
function M.parse_csv_lines(lines)
  local tasks = {}

  for _, line in ipairs(lines or {}) do
    local task = M.parse_csv_line(line)
    if task then
      tasks[task.id] = task
    end
  end

  return tasks
end

return M
