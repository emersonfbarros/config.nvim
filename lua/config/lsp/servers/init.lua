--- Aggregates all LSP server configurations
--- Each server module returns its configuration table

local M = {}

-- Complex servers with extensive configuration
M.gopls = require 'config.lsp.servers.gopls'
-- M.tsc = require 'config.lsp.servers.tsc'
M.vtsls = require 'config.lsp.servers.vtsls'

-- Servers with moderate configuration
M.lua_ls = {
  ---@type lspconfig.settings.lua_ls
  settings = {
    Lua = {
      runtime = {
        version = 'LuaJIT',
      },
      hint = {
        enable = true,
      },
      completion = {
        callSnippet = 'Replace',
      },
      workspace = {
        checkThirdParty = false,
        preloadFileSize = 10000,
        library = {
          vim.env.VIMRUNTIME,
          vim.api.nvim_get_runtime_file('lua/lspconfig', false)[1],
        },
      },
      telemetry = { enable = false },
      diagnostics = {
        globals = { 'Snacks' },
      },
      codeLens = {
        enable = true,
      },
    },
  },
}

M.taplo = {
  on_attach = function(_, bufnr)
    vim.keymap.set('n', 'K', function()
      if vim.fn.expand '%:t' == 'Cargo.toml' and require('crates').popup_available() then
        require('crates').show_popup()
      else
        vim.lsp.buf.hover()
      end
    end, { buffer = bufnr, desc = 'Show Crate Documentation' })
  end,
}

local dotfiles = vim.uv.os_homedir() .. '/.dotfiles'
M.nixd = {
  ---@type lspconfig.settings.nixd
  settings = {
    nixpkgs = {
      expr = 'import <nixpkgs> { }',
    },
    formatting = {
      command = { 'nixfmt' },
    },
    options = {
      nixos = {
        expr = ('(builtins.getFlake "%s").nixosConfigurations.nixos.options'):format(dotfiles),
      },
      home_manager = {
        expr = ('(builtins.getFlake "%s").homeConfigurations.emerson.options'):format(dotfiles),
      },
    },
  },
}

-- Custom server definitions
---@type vim.lsp.Config
-- M['buf_ls'] = {
--   cmd = { 'buf', 'lsp', 'serve', '--timeout=0', '--log-format=text' },
--   filetypes = { 'proto' },
--   root_markers = { 'buf.yaml', '.git' },
-- }

-- Simple servers (no custom configuration)
M.terraformls = {}
M.golangci_lint_ls = {}
-- M.protols = {}
M.buf_ls = {}
M.please = {}
M.statix = {}
M.dockerls = {}
M.docker_compose_language_service = {}
M.bashls = {}
M.jsonls = {}
M.html = {}
M.cssls = {}
M.eslint = {}
M.biome = {}
M.astro = {}
M.nushell = {}

M.ruff = {
  cmd_env = { RUFF_TRACE = 'messages' },
  init_options = {
    settings = {
      logLevel = 'error',
    },
  },
}
M.basedpyright = {
  settings = {
    basedpyright = {
      -- Ruff owns import organization.
      disableOrganizeImports = true,

      analysis = {
        -- Good interactive default; project config can override it.
        diagnosticMode = 'openFilesOnly',
      },
    },
  },
}

-- M.tsgo = { enabled = false }
M.tsc = {
  -- explicitly add default filetypes, so that we can extend
  -- them in related extras
  filetypes = {
    'javascript',
    'javascriptreact',
    'javascript.jsx',
    'typescript',
    'typescriptreact',
    'typescript.tsx',
  },
  settings = {
    ['js/ts'] = {
      inlayHints = {
        enumMemberValues = { enabled = true },
        functionLikeReturnTypes = { enabled = false },
        parameterNames = {
          enabled = 'literals',
          suppressWhenArgumentMatchesName = true,
        },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        variableTypes = { enabled = false },
      },
    },
  },
}

return M
