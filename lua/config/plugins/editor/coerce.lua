local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({
  { src = pack.gh 'gregorias/coop.nvim' },
  { src = pack.gh 'gregorias/coerce.nvim', version = 'v5.0.0' },
}, { lazy = true })

local load = pack.loader({ 'coop.nvim', 'coerce.nvim' }, function()
  require('coerce').setup()

  vim.keymap.set('n', 'cn', '<Plug>(coerce-normal)', { desc = 'Coerce word' })
  vim.keymap.set('n', 'gm', '<Plug>(coerce-motion)', { desc = 'Coerce motion' })
  vim.keymap.set('x', 'gv', '<Plug>(coerce-visual)', { desc = 'Coerce visual' })
end)

lazyload.on_very_lazy(load)
