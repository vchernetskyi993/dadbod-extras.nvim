local M = {}

---@class DadbodExtras.Connection
---@field name string
---@field url string

---@param conn any
---@return boolean
local function valid(conn)
  return type(conn) == "table"
    and type(conn.name) == "string"
    and type(conn.url) == "string"
end

--- Connections of `g:dbs`: a list of `{ name, url }` or a `name -> url` dict.
---@return DadbodExtras.Connection[]
function M.list()
  local dbs = vim.g.dbs or {}
  if vim.islist(dbs) then
    return vim.iter(dbs):filter(valid):totable()
  end
  local conns = vim
    .iter(dbs)
    :map(function(name, url)
      return { name = name, url = url }
    end)
    :filter(valid)
    :totable()
  table.sort(conns, function(a, b)
    return a.name < b.name
  end)
  return conns
end

---@param buf integer
local function fetch_completion(buf)
  local file = "autoload/vim_dadbod_completion.vim"
  if #vim.api.nvim_get_runtime_file(file, false) > 0 then
    vim.fn["vim_dadbod_completion#fetch"](buf)
  end
end

---@param buf integer
---@param conn DadbodExtras.Connection
---@param on_select fun()|nil
local function assign(buf, conn, on_select)
  vim.b[buf].db = conn.url
  vim.b[buf].db_conn = conn.name
  fetch_completion(buf)
  if on_select then
    vim.api.nvim_buf_call(buf, on_select)
  end
end

--- Assigns the current buffer to the connection `name`, or to the picked one,
--- then calls `on_select` in that buffer.
---@param name string|nil
---@param on_select fun()|nil
function M.select(name, on_select)
  local buf = vim.api.nvim_get_current_buf()
  local conns = M.list()
  if #conns == 0 then
    vim.notify("dadbod-extras: no connections in g:dbs", vim.log.levels.WARN)
    return
  end
  if name then
    local conn = vim.iter(conns):find(function(c)
      return c.name == name
    end)
    if not conn then
      vim.notify(
        "dadbod-extras: unknown connection " .. name,
        vim.log.levels.ERROR
      )
      return
    end
    assign(buf, conn, on_select)
    return
  end
  vim.ui.select(conns, {
    prompt = "DB connection",
    format_item = function(conn)
      return conn.name
    end,
  }, function(conn)
    if conn then
      assign(buf, conn, on_select)
    end
  end)
end

return M
