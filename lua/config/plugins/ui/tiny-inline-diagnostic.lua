local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'rachartier/tiny-inline-diagnostic.nvim' }, { lazy = true })

local load = pack.loader('tiny-inline-diagnostic.nvim', function()
  require('tiny-inline-diagnostic').setup {
    preset = 'simple',
    options = {
      multilines = { enabled = true },
    },
  }
end)

lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load)
