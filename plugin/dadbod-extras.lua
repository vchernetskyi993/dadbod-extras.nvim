if vim.g.loaded_dadbod_extras then
  return
end
vim.g.loaded_dadbod_extras = true

vim.filetype.add { extension = { dbout = "dbout" } }

local has_devicons, devicons = pcall(require, "nvim-web-devicons")
if has_devicons then
  devicons.set_icon_by_filetype { dbout = "sql" }
end

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("DadbodExtras", {}),
  pattern = "*/DBExecutePre",
  callback = function(args)
    require("dadbod-extras.outputs").record(args.match)
  end,
})

vim.api.nvim_create_user_command("DBConnection", function(opts)
  require("dadbod-extras.connection").select(
    opts.args ~= "" and opts.args or nil
  )
end, {
  nargs = "?",
  complete = function(arglead)
    return vim
      .iter(require("dadbod-extras.connection").list())
      :map(function(conn)
        return conn.name
      end)
      :filter(function(name)
        return vim.startswith(name, arglead)
      end)
      :totable()
  end,
  desc = "Assign the buffer to a g:dbs connection",
})

vim.api.nvim_create_user_command("DBRun", function(opts)
  require("dadbod-extras.query").run(opts.line1, opts.line2)
end, {
  range = "%",
  desc = "Run the buffer or range with :DB, picking a connection if needed",
})
