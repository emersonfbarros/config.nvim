local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, function()
  require('mini.trailspace').setup {}
end)
