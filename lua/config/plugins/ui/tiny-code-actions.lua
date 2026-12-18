local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'rachartier/tiny-code-action.nvim' }, { lazy = true })

local load = pack.loader('tiny-code-action.nvim', function()
  require('tiny-code-action').setup {
    picker = 'snacks',
  }
end)

lazyload.on_keys({
  {
    '<leader>ca',
    function()
      require('tiny-code-action').code_action {}
    end,
    mode = { 'n', 'x' },
    desc = 'LSP: Code Action',
  },
}, load)
