local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'alexghergh/nvim-tmux-navigation' }, { lazy = true })

local load = pack.loader('nvim-tmux-navigation', function()
  require('nvim-tmux-navigation').setup {
    disable_when_zoomed = true,
  }
end)

lazyload.on_keys({
  { '<C-h>', '<cmd>NvimTmuxNavigateLeft<CR>', desc = 'Navigate left (tmux/nvim)' },
  { '<C-j>', '<cmd>NvimTmuxNavigateDown<CR>', desc = 'Navigate down (tmux/nvim)' },
  { '<C-k>', '<cmd>NvimTmuxNavigateUp<CR>', desc = 'Navigate up (tmux/nvim)' },
  { '<C-l>', '<cmd>NvimTmuxNavigateRight<CR>', desc = 'Navigate right (tmux/nvim)' },
}, load)
