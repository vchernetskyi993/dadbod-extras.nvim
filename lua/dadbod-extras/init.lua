local M = {}

---@alias DadbodExtras.Split "aboveleft"|"belowright"|"topleft"|"botright"

---@type DadbodExtras.Split[]
M.splits = { "aboveleft", "belowright", "topleft", "botright" }

---@class DadbodExtras.OutputsConfig
---@field split DadbodExtras.Split where a selected output's preview window opens

---@class DadbodExtras.Config
---@field outputs DadbodExtras.OutputsConfig

---@type DadbodExtras.Config
M.config = {
  outputs = {
    split = "botright",
  },
}

---@class DadbodExtras.UserConfig
---@field outputs? { split?: DadbodExtras.Split }

---@param config DadbodExtras.UserConfig|nil
function M.setup(config)
  config = vim.tbl_deep_extend("force", M.config, config or {})
  if not vim.tbl_contains(M.splits, config.outputs.split) then
    vim.notify(
      "dadbod-extras: unknown outputs.split " .. tostring(config.outputs.split),
      vim.log.levels.ERROR
    )
    config.outputs.split = M.config.outputs.split
  end
  M.config = config
end

--- `<connection>/<database>` of the current buffer, `<database>` without a
--- connection name (`b:db_conn`), or `""` without a connection (`b:db`).
---@return string
function M.statusline()
  local db = vim.b.db
  local url = type(db) == "table" and db.db_url or db
  if type(url) ~= "string" then
    return ""
  end
  local database = require("dadbod-extras.url").database(url)
  local conn = vim.b.db_conn
  if type(conn) ~= "string" then
    return database
  end
  return conn .. "/" .. database
end

return M
