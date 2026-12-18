return {
  'rachartier/tiny-cmdline.nvim',
  event = 'UIEnter',
  config = function()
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
  end,
}
