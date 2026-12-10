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
--- Result buffers show the ones their query ran on.
---@return string
function M.statusline()
  local db = vim.b.db
  local url = require("dadbod-extras.url")
  if type(db) == "table" and type(db.db_url) == "string" then
    local file = vim.api.nvim_buf_get_name(0)
    local out = require("dadbod-extras.outputs").get(file)
    return out and out.db or url.label(db.db_url)
  end
  if type(db) ~= "string" then
    return ""
  end
  return url.label(db, vim.b.db_conn)
end

return M
