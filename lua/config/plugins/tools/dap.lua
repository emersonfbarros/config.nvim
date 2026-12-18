local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

local M = {}

pack.add({
  pack.gh 'mfussenegger/nvim-dap',
  pack.gh 'nvim-neotest/nvim-nio',
  pack.gh 'rcarriga/nvim-dap-ui',
  pack.gh 'theHamsta/nvim-dap-virtual-text',
  pack.gh 'leoluz/nvim-dap-go',
}, { lazy = true })

M.load = pack.loader({ 'nvim-dap', 'nvim-nio', 'nvim-dap-ui', 'nvim-dap-virtual-text' }, function()
  local dap = require 'dap'
  local dapui = require 'dapui'

  dapui.setup {}
  require('nvim-dap-virtual-text').setup {}

  -- Auto open/close UI
  dap.listeners.before.attach.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.launch.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
  end
  dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
  end

  -- JavaScript/TypeScript adapter
  dap.adapters['pwa-node'] = {
    type = 'server',
    host = 'localhost',
    port = '${port}',
  }

  dap.configurations.javascript = {
    {
      type = 'pwa-node',
      request = 'launch',
      name = 'Launch file',
      program = '${file}',
      cwd = '${workspaceFolder}',
    },
  }

  dap.configurations.typescript = {
    {
      type = 'pwa-node',
      request = 'launch',
      runtimeExecutable = 'bun --inspect',
      name = 'Launch file',
      program = '${file}',
      cwd = '${workspaceFolder}',
    },
  }
end)

M.load_go = pack.loader('nvim-dap-go', function()
  M.load()
  require('dap-go').setup {}
end)

lazyload.on_ft('go', M.load_go)

-- stylua: ignore
lazyload.on_keys({
  { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Toggle Breakpoint' },
  { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, desc = 'Conditional Breakpoint' },
  { '<leader>dc', function() require('dap').continue() end, desc = 'Continue' },
  { '<leader>dC', function() require('dap').run_to_cursor() end, desc = 'Run to Cursor' },
  { '<leader>dg', function() require('dap').goto_() end, desc = 'Go to Line (no execute)' },
  { '<leader>di', function() require('dap').step_into() end, desc = 'Step Into' },
  { '<leader>dj', function() require('dap').down() end, desc = 'Down' },
  { '<leader>dk', function() require('dap').up() end, desc = 'Up' },
  { '<leader>dl', function() require('dap').run_last() end, desc = 'Run Last' },
  { '<leader>do', function() require('dap').step_out() end, desc = 'Step Out' },
  { '<leader>dO', function() require('dap').step_over() end, desc = 'Step Over' },
  { '<leader>dp', function() require('dap').pause() end, desc = 'Pause' },
  { '<leader>dr', function() require('dap').repl.toggle() end, desc = 'Toggle REPL' },
  { '<leader>ds', function() require('dap').session() end, desc = 'Session' },
  { '<leader>dt', function() require('dap').terminate() end, desc = 'Terminate' },
  { '<leader>du', function() require('dapui').toggle() end, desc = 'Toggle DAP UI' },
  { '<leader>dw', function() require('dap.ui.widgets').hover() end, desc = 'Widgets' },
  { '<leader>dR', function() require('dap').clear_breakpoints() end, desc = 'Remove All Breakpoints' },
}, M.load)

return M
