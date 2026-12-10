# dadbod-extras.nvim

Several quality of life improvements for using [vim-dadbod](https://github.com/tpope/vim-dadbod) in Neovim.

- Connections: assign a buffer to one of `g:dbs` with `:DBConnection`.
- Running queries: `:DBRun` runs the buffer or a range, asking for a connection when the buffer has none.
- Query outputs: browse the results of the session's queries with [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim).
- Statusline: the current buffer's database, with a [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) component.
- Result buffers: `dbout` filetype, with the SQL icon from [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons).

Connections are buffer-local: the plugin reads and sets only `b:db`. vim-dadbod's other connection sources (`w:db`, `t:db`, `$DATABASE_URL`, `g:db`) are ignored.

## Requirements

- Neovim 0.10+
- plugin dependencies: see [Installation](#installation)

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "vchernetskyi993/dadbod-extras.nvim",
  dependencies = {
    "tpope/vim-dadbod",
    "kristijanhusak/vim-dadbod-completion", -- optional, refreshed on connection change
    "nvim-telescope/telescope.nvim", -- optional, for the outputs picker
    "nvim-lualine/lualine.nvim", -- optional, for the statusline component
    "nvim-tree/nvim-web-devicons", -- optional, for the database icon
  },
  opts = {
    -- plugin options go here, see configuration below
  },
}
```

## Usage

### Connections

```vim
:DBConnection          " pick one
:DBConnection reports
```

```lua
require("dadbod-extras.connection").select()
require("dadbod-extras.connection").select("reports")
```

Sets the buffer's `b:db` to the connection's URL and `b:db_conn` to its name, and refreshes [vim-dadbod-completion](https://github.com/kristijanhusak/vim-dadbod-completion), when installed. Connections come from `g:dbs`, as a list or a dict:

```lua
vim.g.dbs = {
  { name = "reports", url = "postgres://host/reports" },
}
vim.g.dbs = {
  reports = "postgres://host/reports",
}
```

### Running queries

```vim
:DBRun          " whole buffer
:'<,'>DBRun     " selection
```

```lua
require("dadbod-extras.query").run(line1, line2)
```

Runs the lines with `:DB`. When the buffer has no connection (`b:db`), picks one like `:DBConnection` first.

Map it with `:` rather than `<cmd>`, so a visual selection or a count (`3<localleader>r` runs the cursor line and the next 2) becomes the range:

```lua
vim.keymap.set({ "n", "v" }, "<localleader>r", ":DBRun<cr>")
```

### Query outputs

```vim
:Telescope dadbod outputs
```

```lua
require("telescope").extensions.dadbod.outputs()
```

Lists the outputs of queries run in this session, newest first, with the time, the connection and database (`<connection>/<database>`, as in the statusline) and the query. The preview shows the result; selecting one opens it in the preview window, like `:DB` does.

The database is the last path segment of the connection URL (`app` for `postgres://host/app`, `x.db` for `sqlite:/tmp/x.db`), or its scheme when the URL has no path.

Outputs are kept in memory for the session and listed while their result files, in Neovim's temporary directory, exist.

Pickers other than Telescope, e.g. [snacks.nvim](https://github.com/folke/snacks.nvim) or [fzf-lua](https://github.com/ibhagwan/fzf-lua), are welcome as pull requests. `require("dadbod-extras.outputs").list()` returns the outputs to show.

### Statusline

```lua
require("lualine").setup {
  sections = {
    lualine_x = { "database" },
  },
}
```

```lua
require("dadbod-extras").statusline()
```

Shows `<connection>/<database>` of the current buffer: the connection name from `:DBConnection` (`b:db_conn`) and the database of its URL (`b:db`), named like in the outputs picker. Without a connection name it shows only the database, and nothing when the buffer has no connection. Result buffers show the connection and database their query ran on. The lualine component's icon comes from nvim-web-devicons, when installed; set `icon` to override it.

## Configuration

Defaults:

```lua
require("dadbod-extras").setup {
  outputs = {
    split = "botright", -- "aboveleft" | "belowright" | "topleft" | "botright"
  },
}
```

- `outputs.split`: where a selected output's preview window opens.

## License

MIT
