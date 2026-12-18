local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({
  pack.gh 'nvim-lua/plenary.nvim',
  pack.gh 'nvimtools/none-ls.nvim',
}, { lazy = true })

local load = pack.loader({ 'plenary.nvim', 'none-ls.nvim' }, function()
  local null_ls = require 'null-ls'

  null_ls.setup {
    sources = {
      -- Code actions
      null_ls.builtins.code_actions.gomodifytags,
      null_ls.builtins.code_actions.impl,
      null_ls.builtins.code_actions.statix,

      -- Diagnostics
      null_ls.builtins.diagnostics.checkmake,
      -- null_ls.builtins.diagnostics.editorconfig_checker,
      null_ls.builtins.diagnostics.hadolint,
      null_ls.builtins.diagnostics.statix,
    },
  }
end)

lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load)
