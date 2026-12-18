return {
  'rachartier/tiny-code-action.nvim',
  dependencies = {
    {
      'folke/snacks.nvim',
      opts = {
        terminal = {},
      },
    },
  },
  event = 'LspAttach',
  opts = {},
  init = function()
    vim.keymap.set({ 'n', 'x' }, '<leader>ca', function()
      require('tiny-code-action').code_action {}
    end, { noremap = true, silent = true, desc = 'LSP: Code Action' })
  end,
}
