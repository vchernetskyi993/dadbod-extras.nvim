local M = {}

--- Runs lines `line1`..`line2` of the current buffer with `:DB`, picking a
--- connection first when the buffer has none (`b:db`).
---@param line1 integer
---@param line2 integer
function M.run(line1, line2)
  local function execute()
    vim.cmd.DB { range = { line1, line2 } }
  end
  if vim.b.db then
    execute()
  else
    require("dadbod-extras.connection").select(nil, execute)
  end
end

return M
