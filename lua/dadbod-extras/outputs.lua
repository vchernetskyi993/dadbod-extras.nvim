-- Query outputs of the session, recorded on vim-dadbod's `DBExecutePre`.

local M = {}

local max_query_length = 1000
local max_query_lines = 200

---@class DadbodExtras.Output
---@field file string result file
---@field db string database the query ran on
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

---@param match string `<result file>/DBExecutePre`
function M.record(match)
  local file = match:gsub("/DBExecutePre$", "")
  local query = vim.fn.getbufvar(file, "db", {})
  if type(query) ~= "table" or type(query.db_url) ~= "string" then
    return
  end
  outputs[file] = {
    file = file,
    db = require("dadbod-extras.url").database(query.db_url),
    query = read_query(query.input),
    time = os.time(),
  }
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
