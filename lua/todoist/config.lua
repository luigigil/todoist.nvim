local M = {}

local defaults = {
  sync_on_load = true,
  filters = {},
  telescope = {},
}

local config = vim.deepcopy(defaults)

local function validate(cfg)
  if cfg.sync_on_load ~= nil and type(cfg.sync_on_load) ~= "boolean" then
    vim.notify("todoist.nvim: sync_on_load must be a boolean", vim.log.levels.ERROR)
    return false
  end

  if cfg.filters ~= nil then
    if type(cfg.filters) ~= "table" then
      vim.notify("todoist.nvim: filters must be a table of strings", vim.log.levels.ERROR)
      return false
    end
    for i, filter in ipairs(cfg.filters) do
      if type(filter) ~= "string" then
        vim.notify("todoist.nvim: filters[" .. i .. "] must be a string", vim.log.levels.ERROR)
        return false
      end
    end
  end

  if cfg.telescope ~= nil and type(cfg.telescope) ~= "table" then
    vim.notify("todoist.nvim: telescope must be a table", vim.log.levels.ERROR)
    return false
  end

  return true
end

function M.setup(user_config)
  user_config = user_config or {}

  if not validate(user_config) then
    return
  end

  config = vim.tbl_deep_extend("force", defaults, user_config)
end

function M.get()
  return config
end

return M
