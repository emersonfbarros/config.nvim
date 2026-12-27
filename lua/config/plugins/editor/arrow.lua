local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'otavioschwanck/arrow.nvim' }, { lazy = true })

local load = pack.loader('arrow.nvim', function()
  require('arrow').setup {
    show_icons = true,
    leader_key = '<leader>;',
    buffer_leader_key = '<leader>m',
    separate_by_branch = true,
    mappings = {
      edit = 'e',
      delete_mode = 'd',
      clear_all_items = 'C',
      toggle = 's',
      open_vertical = 'v',
      open_horizontal = '-',
      quit = 'q',
      remove = 'x',
      next_item = ']',
      prev_item = '[',
    },
  }
end)

lazyload.on_keys({
  { '<leader>;', desc = 'Arrow (bookmarks)' },
  { '<leader>m', desc = 'Arrow (buffer)' },
}, load)
