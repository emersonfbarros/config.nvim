local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ { src = pack.gh 'gregorias/coerce.nvim', version = 'v6.0.1' } }, { lazy = true })

local load = pack.loader('coerce.nvim', function()
  require('coerce').setup()

  local cases = require('coerce.cases').cases
  local coerce_mode = require 'coerce.mode'
  local conversion = require 'coerce.conversion'
  local notify = require('coerce.vim.notify').notify

  local bindings = {
    { prefix = 'cr', mode = 'n', group = 'Coerce word', coerce = coerce_mode.normal_mode },
    { prefix = '<leader>cc', mode = 'n', group = 'Coerce', coerce = coerce_mode.normal_mode },
    { prefix = '<leader>ccl', mode = 'n', group = 'Coerce word (no LSP)', coerce = coerce_mode.normal_no_lsp_mode },
    { prefix = '<leader>ccm', mode = 'n', group = 'Coerce motion', coerce = coerce_mode.motion_mode },
    { prefix = '<leader>cc', mode = 'x', group = 'Coerce selection', coerce = coerce_mode.visual_mode },
  }

  local wk_specs = {}
  for _, binding in ipairs(bindings) do
    table.insert(wk_specs, { binding.prefix, group = binding.group, mode = binding.mode })
    for _, case in ipairs(cases) do
      vim.keymap.set(binding.mode, binding.prefix .. case.keymap, function()
        conversion.spawn_coerce(binding.coerce, case.case, notify)
      end, { desc = case.description, silent = true })
    end
  end

  local ok, wk = pcall(require, 'which-key')
  if ok then
    wk.add(wk_specs)
  end
end)

lazyload.on_very_lazy(load)
