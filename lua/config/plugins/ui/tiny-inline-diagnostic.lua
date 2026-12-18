return {
  'rachartier/tiny-inline-diagnostic.nvim',
  event = 'LspAttach',
  priority = 1000,
  opts = {
    preset = 'simple',
    options = {
      multilines = { enabled = true },
    },
  },
}
