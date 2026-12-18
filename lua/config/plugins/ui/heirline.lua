local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'rebelot/heirline.nvim' }, { lazy = true })

local load = pack.loader('heirline.nvim', function()
  require 'config.ui.heirline'
end)

lazyload.on_event('UIEnter', load)
