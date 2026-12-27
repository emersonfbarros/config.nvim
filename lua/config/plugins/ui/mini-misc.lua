local lazyload = require 'config.lazyload'

-- Provided by the consolidated mini.nvim package (installed in ui/mini-icons.lua).
local mini_misc = require 'mini.misc'

-- Restore last cursor position on FileType (respects `nvim file +line`, opens folds, centers)
mini_misc.setup_restore_cursor {
  ignore_filetype = { 'gitcommit', 'gitrebase', 'svn', 'hgcommit' },
}

-- Sync Kitty outer padding with kanagawa-dragon background once the UI attaches.
-- Guarded to direct Kitty sessions (not tmux / generic PTYs) to avoid OSC 11 timeout warnings.
local is_direct_kitty = not vim.env.TMUX and (vim.env.TERM or ''):find('kitty', 1, true) ~= nil
if is_direct_kitty then
  lazyload.on_event('UIEnter', function()
    mini_misc.setup_termbg_sync()
  end)
end
