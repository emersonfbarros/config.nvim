local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({
  pack.gh 'nvim-lua/plenary.nvim',
  pack.gh 'NeogitOrg/neogit',
}, { lazy = true })

local load = pack.loader({ 'plenary.nvim', 'neogit' }, function()
  require('config.plugins.git.codediff').load()
  require('neogit').setup {
    graph_style = 'kitty',
    integrations = {
      diffview = false,
      codediff = true,
    },
  }
end)

lazyload.on_cmd('Neogit', load)
lazyload.on_keys({
  { '<leader>gg', '<cmd>Neogit<CR>', desc = '[G]it Neo[g]it' },
}, load)
