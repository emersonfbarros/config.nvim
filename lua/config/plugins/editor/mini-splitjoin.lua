local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
-- Remapped from default `gS` to `<leader>cj` to avoid colliding with vtsls `gS`.
local loaded = false
local function load()
  if loaded then
    return
  end
  loaded = true
  require('mini.splitjoin').setup {
    mappings = {
      toggle = '<leader>cj',
    },
  }
end

lazyload.on_keys({
  { '<leader>cj', mode = { 'n', 'x' }, desc = 'Split/Join arguments' },
}, load)
