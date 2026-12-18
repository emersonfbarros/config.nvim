return {
  'echasnovski/mini.trailspace',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    require('mini.trailspace').setup {}
  end,
}
