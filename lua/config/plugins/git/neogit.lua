return {
  {
    'NeogitOrg/neogit',
    dependencies = {
      'esmuellert/codediff.nvim',
      'folke/snacks.nvim',
    },
    cmd = 'Neogit',
    keys = require('config.keymaps.plugins').neogit,
    opts = {
      graph_style = 'kitty',
      integrations = {
        diffview = false, -- desabilita caso você também tenha o diffview
        codediff = true, -- força a habilitação do codediff
      },
    },
  },
}
