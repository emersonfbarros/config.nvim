local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'rachartier/tiny-cmdline.nvim' }, { lazy = true })

local load = pack.loader('tiny-cmdline.nvim', function()
  vim.o.cmdheight = 0

  local cmdline = require 'tiny-cmdline'
  ---@diagnostic disable: missing-fields
  cmdline.setup {
    on_reposition = cmdline.adapters.blink,
    width = {
      value = '80%',
      max = 140,
    },
    position = {
      y = '36%',
    },
  }
end)

lazyload.on_event('UIEnter', load)
