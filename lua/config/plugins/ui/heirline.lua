return {
  'rebelot/heirline.nvim',
  event = 'UIEnter',
  dependencies = {
    'echasnovski/mini.icons',
    'lewis6991/gitsigns.nvim',
  },
  config = function()
    require 'config.ui.heirline'
  end,
}
