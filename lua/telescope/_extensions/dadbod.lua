local has_telescope, telescope = pcall(require, "telescope")
if not has_telescope then
  error("dadbod-extras: the telescope extension requires telescope.nvim")
end

local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local conf = require("telescope.config").values
local entry_display = require("telescope.pickers.entry_display")
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")
local previewers = require("telescope.previewers")

---@param items DadbodExtras.Output[]
local function entry_maker(items)
  local db_width = vim.iter(items):fold(0, function(width, out)
    return math.max(width, vim.fn.strdisplaywidth(out.db))
  end)
  local display = entry_display.create {
    separator = "  ",
    items = { { width = 8 }, { width = db_width }, { remaining = true } },
  }
  ---@param out DadbodExtras.Output
  return function(out)
    return {
      value = out,
      ordinal = out.db .. " " .. out.query,
      display = function()
        return display {
          { os.date("%H:%M:%S", out.time), "Comment" },
          { out.db, "Identifier" },
          { out.query },
        }
      end,
    }
  end
end

local function previewer()
  return previewers.new_buffer_previewer {
    title = "DB output",
    define_preview = function(self, entry)
      local lines = vim.fn.readfile(entry.value.file)
      vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
    end,
  }
end

local function attach_mappings(prompt_bufnr)
  actions.select_default:replace(function()
    local entry = action_state.get_selected_entry()
    actions.close(prompt_bufnr)
    if entry then
      vim.cmd.pedit {
        args = { entry.value.file },
        mods = { split = require("dadbod-extras").config.outputs.split },
      }
    end
  end)
  return true
end

local function outputs(opts)
  opts = opts or {}
  local items = require("dadbod-extras.outputs").list()
  if #items == 0 then
    vim.notify("dadbod-extras: no query outputs yet", vim.log.levels.INFO)
    return
  end
  pickers
    .new(opts, {
      prompt_title = "DB outputs",
      finder = finders.new_table {
        results = items,
        entry_maker = entry_maker(items),
      },
      sorter = conf.generic_sorter(opts),
      previewer = previewer(),
      attach_mappings = attach_mappings,
    })
    :find()
end

return telescope.register_extension {
  exports = {
    outputs = outputs,
  },
}
