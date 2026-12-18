local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
-- Complements tiny-cmdline.nvim + blink.cmp: autocorrect + range autopeek only.
lazyload.on_event('CmdlineEnter', function()
  require('mini.cmdline').setup {
    -- blink.cmp owns cmdline completion and <Left>/<Right> arrow navigation;
    -- map_arrows must also be false because mini.cmdline checks it independently.
    autocomplete = { enable = false, map_arrows = false },
    autocorrect = { enable = true },
    autopeek = { enable = true },
  }
end)
