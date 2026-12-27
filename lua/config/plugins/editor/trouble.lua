local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

local M = {}

pack.add({ pack.gh 'folke/trouble.nvim' }, { lazy = true })

M.load = pack.loader('trouble.nvim', function()
  require('trouble').setup {
    focus = true,
  }
end)

lazyload.on_cmd('Trouble', M.load)
lazyload.on_keys({
  { '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', desc = 'Diagnostics (Trouble)' },
  { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', desc = 'Buffer Diagnostics (Trouble)' },
  { '<leader>xs', '<cmd>Trouble symbols toggle focus=false<CR>', desc = 'Symbols (Trouble)' },
  { '<leader>xl', '<cmd>Trouble lsp toggle focus=false win.position=right<CR>', desc = 'LSP References (Trouble)' },
  { '<leader>xL', '<cmd>Trouble loclist toggle<CR>', desc = 'Location List (Trouble)' },
  { '<leader>xQ', '<cmd>Trouble qflist toggle<CR>', desc = 'Quickfix List (Trouble)' },
  {
    '[x',
    function()
      if require('trouble').is_open() then
        require('trouble').prev { skip_groups = true, jump = true }
      else
        local ok, err = pcall(vim.cmd.cprev)
        if not ok then
          vim.notify(err, vim.log.levels.ERROR)
        end
      end
    end,
    desc = 'Previous Trouble/Quickfix item',
  },
  {
    ']x',
    function()
      if require('trouble').is_open() then
        require('trouble').next { skip_groups = true, jump = true }
      else
        local ok, err = pcall(vim.cmd.cnext)
        if not ok then
          vim.notify(err, vim.log.levels.ERROR)
        end
      end
    end,
    desc = 'Next Trouble/Quickfix item',
  },
}, M.load)

return M
