local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

local M = {}

pack.add({ pack.gh 'stevearc/conform.nvim' }, { lazy = true })

local function js_formatter()
  return function(bufnr)
    local has_prettier = vim.fs.root(bufnr, {
      '.prettierrc',
      '.prettierrc.json',
      '.prettierrc.yml',
      '.prettierrc.yaml',
      '.prettierrc.json5',
      '.prettierrc.js',
      '.prettierrc.cjs',
      'prettier.config.js',
      'prettier.config.cjs',
      '.prettierrc.mjs',
      'prettier.config.mjs',
      '.prettierrc.toml',
    }) ~= nil
    return has_prettier and { 'prettier' } or { 'biome' }
  end
end

M.load = pack.loader('conform.nvim', function()
  require('conform').setup {
    formatters_by_ft = {
      css = { 'prettier' },
      go = { 'gofumpt' },
      html = { 'prettier' },
      javascript = js_formatter(),
      javascriptreact = js_formatter(),
      json = { 'jq' },
      lua = { 'stylua' },
      markdown = { 'prettier' },
      nix = { 'nixfmt' },
      nu = { 'nufmt' },
      proto = { 'buf' },
      sh = { 'shfmt' },
      typescript = js_formatter(),
      typescriptreact = js_formatter(),
      yaml = { 'prettier' },
      python = { 'ruff_fix', 'ruff_format', 'ruff_organize_imports' },
      ['_'] = { 'trim_whitespace', 'trim_newlines' },
    },
    default_format_opts = {
      lsp_format = 'fallback',
    },
    inherit = true,
    formatters = {
      golines = {
        prepend_args = { '-m', '150' },
      },
      shfmt = {
        prepend_args = { '-i', '2' },
      },
    },
  }
end)

function M.formatexpr()
  M.load()
  return require('conform').formatexpr()
end

-- Use conform for gq formatting (loads lazily on first gq)
vim.o.formatexpr = "v:lua.require'config.plugins.coding.conform'.formatexpr()"

lazyload.on_event('BufWritePre', M.load)
lazyload.on_cmd('ConformInfo', M.load)
lazyload.on_keys({
  {
    '<leader>cf',
    function()
      if vim.b.jupynvim_filetype ~= nil and vim.fn.mode() == 'n' then
        vim.notify('Use visual selection inside a code cell to format in jupynvim notebooks', vim.log.levels.INFO, { title = 'Conform' })
        return
      end
      require('conform').format {
        lsp_format = 'fallback',
        timeout_ms = 3000,
      }
    end,
    mode = { 'n', 'v' },
    desc = 'Format buffer',
  },
  {
    '<leader>cF',
    function()
      require('conform').format {
        formatters = { 'injected' },
        timeout_ms = 3000,
      }
    end,
    mode = { 'n', 'v' },
    desc = 'Format injected languages',
  },
}, M.load)

return M
