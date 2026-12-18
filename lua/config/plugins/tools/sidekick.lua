local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'folke/sidekick.nvim' }, { lazy = true })

local load = pack.loader('sidekick.nvim', function()
  require('sidekick').setup {
    cli = {
      mux = {
        backend = 'tmux',
        enabled = true,
      },
    },
    nes = {
      enabled = false,
    },
  }
end)

-- stylua: ignore
lazyload.on_keys({
  { '<leader>ac', function() require('sidekick.cli').toggle { name = 'cursor', focus = true } end, desc = 'Sidekick Toggle Cursor agent' },
  { '<leader>as', function() require('sidekick.cli').select() end, desc = 'Select CLI' },
  { '<leader>at', function() require('sidekick.cli').send { msg = '{this}' } end, mode = { 'x', 'n' }, desc = 'Send This' },
  { '<leader>av', function() require('sidekick.cli').send { msg = '{selection}' } end, mode = { 'x' }, desc = 'Send Visual Selection' },
  { '<leader>ap', function() require('sidekick.cli').prompt() end, mode = { 'n', 'x' }, desc = 'Sidekick Select Prompt' },
  { '<c-.>', function() require('sidekick.cli').focus() end, mode = { 'n', 'x', 'i', 't' }, desc = 'Sidekick Switch Focus' },
}, load)
