local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

local M = {}

pack.add({
  { src = pack.gh 'rafamadriz/friendly-snippets' },
  { src = pack.gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' },
  { src = pack.gh 'saghen/blink.cmp', version = vim.version.range '1.*' },
}, { lazy = true })

M.load = pack.loader({ 'friendly-snippets', 'LuaSnip', 'blink.cmp' }, function()
  require('luasnip').setup {
    history = true,
    delete_check_events = 'TextChanged',
  }
  require('luasnip.loaders.from_vscode').lazy_load()

  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  require('blink.cmp').setup {
    keymap = {
      preset = 'default',
      ['<C-y>'] = { 'select_and_accept' },
    },
    appearance = {
      nerd_font_variant = 'mono',
    },
    completion = {
      accept = {
        auto_brackets = {
          enabled = true,
        },
      },
      menu = {
        draw = {
          treesitter = { 'lsp' },
          columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 } },
        },
        border = 'single',
        winhighlight = 'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None',
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200,
        window = {
          border = 'single',
        },
      },
      ghost_text = {
        enabled = false,
      },
    },
    sources = {
      default = { 'lsp', 'path', 'snippets', 'buffer' },
      per_filetype = {
        sql = { 'snippets', 'dadbod', 'buffer' },
        lua = { 'lazydev', 'lsp', 'path', 'snippets' },
      },
      providers = {
        buffer = {
          min_keyword_length = 3,
          max_items = 5,
        },
        dadbod = { name = 'Dadbod', module = 'vim_dadbod_completion.blink' },
        lazydev = {
          name = 'lazydev',
          module = 'lazydev.integrations.blink',
          -- Lazydev provides completions from Neovim runtime, prioritize it for Lua
          score_offset = 100,
          -- Don't show in other filetypes (it's only in per_filetype.lua anyway)
          fallbacks = { 'lsp' },
        },
      },
    },
    snippets = { preset = 'luasnip' },
    fuzzy = { implementation = 'prefer_rust_with_warning' },
    signature = {
      enabled = true,
      window = {
        border = 'single',
      },
    },
  }
end)

--- Return blink.cmp LSP capabilities without forcing full LuaSnip/completion setup
--- before InsertEnter.
---@param capabilities? lsp.ClientCapabilities
---@return lsp.ClientCapabilities
function M.get_lsp_capabilities(capabilities)
  pack.packadd 'blink.cmp'
  return require('blink.cmp').get_lsp_capabilities(capabilities)
end

lazyload.on_event({ 'InsertEnter', 'CmdlineEnter' }, M.load)

return M
