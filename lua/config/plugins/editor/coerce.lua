return {
  'gregorias/coerce.nvim',
  event = 'VeryLazy',
  tag = 'v5.0.0',
  config = function()
    require('coerce').setup()

    vim.keymap.set('n', 'cn', '<Plug>(coerce-normal)', { desc = 'Coerce word' })
    vim.keymap.set('n', 'gm', '<Plug>(coerce-motion)', { desc = 'Coerce motion' })
    vim.keymap.set('x', 'gv', '<Plug>(coerce-visual)', { desc = 'Coerce visual' })
    -- myVar
  end,
}
