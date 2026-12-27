local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

vim.g.db_ui_use_nerd_fonts = 1

pack.add({
  pack.gh 'tpope/vim-dadbod',
  pack.gh 'kristijanhusak/vim-dadbod-completion',
  pack.gh 'kristijanhusak/vim-dadbod-ui',
}, { lazy = true })

local load_ui = pack.loader { 'vim-dadbod', 'vim-dadbod-completion', 'vim-dadbod-ui' }
local load_completion = pack.loader { 'vim-dadbod', 'vim-dadbod-completion' }

lazyload.on_cmd({ 'DB', 'DBUI', 'DBUIToggle', 'DBUIAddConnection', 'DBUIFindBuffer' }, load_ui)
lazyload.on_ft({ 'sql', 'mysql', 'plsql' }, load_completion)

package.preload['vim_dadbod_completion.blink'] = function()
  load_completion()
  package.preload['vim_dadbod_completion.blink'] = nil
  package.loaded['vim_dadbod_completion.blink'] = nil
  return require 'vim_dadbod_completion.blink'
end
