local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
local loaded = false
local function load()
  if loaded then
    return
  end
  loaded = true
  require('mini.align').setup {}
end

lazyload.on_keys({
  { 'ga', mode = { 'n', 'x' }, desc = 'Align' },
  { 'gA', mode = { 'n', 'x' }, desc = 'Align (with preview)' },
}, load)
