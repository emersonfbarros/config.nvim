local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({
  pack.gh 'nvim-neotest/nvim-nio',
  pack.gh 'nvim-lua/plenary.nvim',
  pack.gh 'antoinemadec/FixCursorHold.nvim',
  pack.gh 'fredrikaverpil/neotest-golang',
  pack.gh 'nvim-neotest/neotest-jest',
  pack.gh 'nvim-neotest/neotest',
}, { lazy = true })

local load = pack.loader({
  'nvim-nio',
  'plenary.nvim',
  'FixCursorHold.nvim',
  'neotest-golang',
  'neotest-jest',
  'neotest',
}, function()
  require('config.plugins.coding.treesitter').load()

  local neotest_ns = vim.api.nvim_create_namespace 'neotest'
  vim.diagnostic.config({
    virtual_text = {
      format = function(diagnostic)
        local msg = diagnostic.message:gsub('\n', ' '):gsub('\t', ' '):gsub('%s+', ' '):gsub('^%s+', '')
        return msg
      end,
    },
  }, neotest_ns)

  ---@diagnostic disable-next-line: missing-fields
  require('neotest').setup {
    adapters = {
      require 'neotest-golang' {
        go_list_args = { '-tags=wireinject,integration' },
        go_test_args = {
          '-v',
          '-count=1',
          '-race',
          '-coverprofile=' .. vim.fn.getcwd() .. '/coverage.out',
          '-parallel=1',
          '-tags=wireinject,integration',
        },
      },
      require 'neotest-jest' {
        jestCommand = 'npm test --',
        jestConfigFile = 'jest.config.js',
        env = { CI = true },
        cwd = function()
          return vim.fn.getcwd()
        end,
      },
    },
    discovery = {
      enabled = true,
      concurrent = 0,
    },
    running = {
      concurrent = true,
    },
    summary = {
      animated = true,
    },
    status = {
      virtual_text = true,
    },
    output = {
      open_on_run = false,
    },
    quickfix = {
      open = function()
        vim.cmd 'Trouble qflist toggle'
      end,
    },
  }
end)

-- stylua: ignore
lazyload.on_keys({
  { '<leader>tt', function() require('neotest').run.run() end, desc = 'Run Nearest Test' },
  { '<leader>tf', function() require('neotest').run.run(vim.fn.expand '%') end, desc = 'Run File Tests' },
  { '<leader>tT', function() require('neotest').run.run(vim.uv.cwd()) end, desc = 'Run All Tests' },
  { '<leader>tS', function() require('neotest').run.run { suite = true } end, desc = 'Run Test Suite' },
  { '<leader>tl', function() require('neotest').run.run_last() end, desc = 'Run Last Test' },
  { '<leader>ts', function() require('neotest').summary.toggle() end, desc = 'Toggle Summary' },
  { '<leader>to', function() require('neotest').output.open { enter = true, auto_close = true } end, desc = 'Show Output' },
  { '<leader>tp', function() require('neotest').output_panel.toggle() end, desc = 'Toggle Output Panel' },
  { '<leader>tq', function() require('neotest').run.stop() end, desc = 'Stop Test' },
  { '<leader>ta', function() require('neotest').run.attach() end, desc = 'Attach to Test' },
  { '<leader>tw', function() require('neotest').watch.toggle(vim.fn.expand '%') end, desc = 'Watch File' },
  {
    '<leader>td',
    function()
      require('neotest').summary.close()
      require('neotest').output_panel.close()
      if vim.bo.filetype == 'go' then
        require('config.plugins.tools.dap').load_go()
        require('dap-go').debug_test()
      else
        require('config.plugins.tools.dap').load()
        require('neotest').run.run { suite = false, strategy = 'dap' }
      end
    end,
    desc = 'Debug Nearest Test',
  },
}, load)
