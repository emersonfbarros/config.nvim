local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'folke/which-key.nvim' }, { lazy = true })

local load = pack.loader('which-key.nvim', function()
  require('which-key').setup {
    preset = 'helix',
    plugins = {
      spelling = {
        enabled = true,
        suggestions = 20,
      },
    },
    spec = {
      mode = { 'n', 'v' },
      -- Leader groups
      { '<leader>a', group = 'AI/Sidekick', icon = '󰚩' },
      { '<leader>b', group = 'Buffer', icon = '' },
      { '<leader>c', group = 'Code', icon = '' },
      { '<leader>cc', group = 'Coerce' },
      { '<leader>d', group = 'Debug', icon = '' },
      { '<leader>f', group = 'File/Find', icon = '' },
      { '<leader>g', group = 'Git', icon = '󰊢' },
      { '<leader>gh', group = 'Hunks' },
      { '<leader>G', group = 'GitHub/Go', icon = '' },
      { '<leader>n', group = 'Notifications / Notebook', icon = '' },
      { '<leader>s', group = 'Search', icon = '' },
      { '<leader>t', group = 'Test', icon = '' },
      { '<leader>u', group = 'UI/Toggle', icon = '' },
      { '<leader>w', group = 'Window', icon = '' },
      { '<leader>x', group = 'Trouble/Diagnostics', icon = '' },

      -- Bracket groups
      { '[', group = 'Prev' },
      { ']', group = 'Next' },

      -- Go-to groups
      { 'g', group = 'Goto' },
      { 'gs', group = 'Surround' },

      -- Hidden
      { '<leader><tab>', hidden = true },
    },
  }
end)

lazyload.on_very_lazy(load)
