local M = require("lualine.component"):extend()

function M:init(options)
  if options.icon == nil then
    local ok, devicons = pcall(require, "nvim-web-devicons")
    options.icon = ok and devicons.get_icon_by_filetype("sql") or nil
  end
  M.super.init(self, options)
end

function M.update_status()
  local status = require("dadbod-extras").statusline()
  return require("lualine.utils.utils").stl_escape(status)
end

return M
