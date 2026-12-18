local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'neovim/nvim-lspconfig' }, { lazy = true })

local load = pack.loader('nvim-lspconfig', function()
  local blink = require 'config.plugins.coding.blink-cmp'
  local lsp = require 'config.lsp'

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('nvim-lsp-attach', { clear = true }),
    callback = function(event)
      local bufnr = event.buf
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if not client then
        return
      end

      lsp.on_attach(client, bufnr)
    end,
  })

  -- LSP progress notifications via snacks.notifier (replaces fidget.nvim)
  local spinner = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }
  vim.api.nvim_create_autocmd('LspProgress', {
    group = vim.api.nvim_create_augroup('nvim-lsp-progress', { clear = true }),
    ---@param ev { data: { client_id: integer, params: lsp.ProgressParams } }
    callback = function(ev)
      local value = ev.data.params.value
      local status = vim.lsp.status()
      if status == '' and value.kind ~= 'end' then
        return
      end
      vim.notify(status ~= '' and status or 'Done', vim.log.levels.INFO, {
        id = 'lsp_progress_' .. tostring(ev.data.client_id),
        title = 'LSP Progress',
        opts = function(notif)
          notif.icon = value.kind == 'end' and ' ' or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
        end,
      })
    end,
  })

  -- Setup diagnostics
  lsp.setup_diagnostics()

  -- Load server configurations
  local servers = require 'config.lsp.servers'

  -- Extend LSP capabilities with blink.cmp
  local blink_cmp_capabilities = blink.get_lsp_capabilities()
  local client_capabilities = vim.lsp.protocol.make_client_capabilities()
  local merged_capabilities = vim.tbl_deep_extend('force', {}, client_capabilities, blink_cmp_capabilities)

  -- Configure and enable each server
  for server, opts in pairs(servers) do
    opts.capabilities = vim.tbl_deep_extend('force', {}, merged_capabilities, opts.capabilities or {})
    vim.lsp.config(server, opts)
    vim.lsp.enable(server)
  end
end)

lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load)
