local lang_opts = {
  updateImportsOnFileMove = { enabled = 'always' },
  suggest = {
    completeFunctionCalls = true,
  },
  preferences = {
    quoteStyle = 'auto',
    importModuleSpecifierEnding = 'minimal',
    importModuleSpecifier = 'shortest',
  },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = 'literals' },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}

---@type vim.lsp.Config
return {
  settings = {
    typescript = lang_opts,
    javascript = lang_opts,
  },
}
