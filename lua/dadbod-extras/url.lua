local M = {}

---@param url string
---@return string|nil
local function path(url)
  local base = url:match("^[^?#]*")
  if base:find("://", 1, true) then
    return base:match("://[^/]*(/.*)$")
  end
  return base:match(":(/[^:]*)$")
end

---@param str string
---@return string
local function percent_decode(str)
  local decoded = str:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end)
  return decoded
end

--- Last path segment of the URL, or its scheme. Never the credentials.
---@param url string
---@return string
function M.database(url)
  local url_path = path(url)
  local database = url_path and url_path:match("([^/]+)$")
  if database then
    return percent_decode(database)
  end
  return url:match("^(.-):/") or url:match("^[^:]*")
end

--- `<connection>/<database>` of the URL, or `<database>` without `conn`.
---@param url string
---@param conn any connection name
---@return string
function M.label(url, conn)
  local database = M.database(url)
  if type(conn) ~= "string" then
    return database
  end
  return conn .. "/" .. database
end

return M
