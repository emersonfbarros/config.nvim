local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
local loaded = false
local function load()
  if loaded then
    return
  end
  loaded = true
  require('mini.surround').setup {
    mappings = {
      add = 'gsa',
      delete = 'gsd',
      find = 'gsf',
      find_left = 'gsF',
      highlight = 'gsh',
      replace = 'gsr',
      update_n_lines = 'gsn',
    },
  }
end

lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load)
lazyload.on_very_lazy(load)
