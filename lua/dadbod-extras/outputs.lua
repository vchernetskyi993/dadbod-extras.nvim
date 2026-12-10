-- Query outputs of the session, recorded on vim-dadbod's `DBExecutePre`.

local M = {}

local max_query_length = 1000
local max_query_lines = 200

---@class DadbodExtras.Output
---@field file string result file
---@field conn string|nil connection name the query ran on
---@field db string `<connection>/<database>` the query ran on
---@field query string query text, on one line
---@field time integer

---@type table<string, DadbodExtras.Output> result file -> output
local outputs = {}

---@param input string|nil
---@return string
local function read_query(input)
  if not input or vim.fn.filereadable(input) == 0 then
    return ""
  end
  local lines = vim.fn.readfile(input, "", max_query_lines)
  local text = vim.trim((table.concat(lines, " "):gsub("%s+", " ")))
  if #text > max_query_length then
    text = text:sub(1, max_query_length) .. "…"
  end
  return text
end

--- Connection name of the buffer the query runs from, when the query uses
--- that buffer's `b:db`. A rerun from the result buffer keeps the previous one.
---@param file string result file
---@param url string
---@return string|nil
local function query_conn(file, url)
  if vim.b.db == url and type(vim.b.db_conn) == "string" then
    return vim.b.db_conn
  end
  return outputs[file] and outputs[file].conn
end

---@param match string `<result file>/DBExecutePre`
function M.record(match)
  local file = match:gsub("/DBExecutePre$", "")
  local query = vim.fn.getbufvar(file, "db", {})
  if type(query) ~= "table" or type(query.db_url) ~= "string" then
    return
  end
  local conn = query_conn(file, query.db_url)
  outputs[file] = {
    file = file,
    conn = conn,
    db = require("dadbod-extras.url").label(query.db_url, conn),
    query = read_query(query.input),
    time = os.time(),
  }
end

---@param file string result file
---@return DadbodExtras.Output|nil
function M.get(file)
  return outputs[file]
end

--- Outputs whose result file still exists, newest first.
---@return DadbodExtras.Output[]
function M.list()
  local results = vim
    .iter(vim.tbl_values(outputs))
    :filter(function(out)
      return vim.fn.filereadable(out.file) == 1
    end)
    :totable()
  table.sort(results, function(a, b)
    if a.time ~= b.time then
      return a.time > b.time
    end
    return a.file > b.file
  end)
  return results
end

return M
