return {
  ---@type lspconfig.settings.gopls
  settings = {
    gopls = {
      buildFlags = { '-tags=wireinject' },
      codelenses = {
        test = true,
      },
      hints = {
        rangeVariableTypes = true,
        parameterNames = true,
        constantValues = true,
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        functionTypeParameters = true,
      },
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        useany = true,
      },
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      directoryFilters = { '-**/node_modules', '-**/.git', '-**/.vscode', '-**/.idea', '-**/.vscode-test', '-**/plz-out', '-**/.plz-cache' },
      semanticTokens = true,
    },
  },
  on_attach = function(client, _)
    if not client.server_capabilities.semanticTokensProvider then
      local semantic = client.config.capabilities.textDocument.semanticTokens
      client.server_capabilities.semanticTokensProvider = {
        full = true,
        legend = {
          tokenTypes = semantic.tokenTypes,
          tokenModifiers = semantic.tokenModifiers,
        },
        range = true,
      }
    end
  end,
}
