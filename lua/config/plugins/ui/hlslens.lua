return {
  'kevinhwang91/nvim-hlslens',
  -- Load on first search-motion press as well (n/N/*/#/g*/g#);
  -- keymaps defined in config/keymaps/plugins.lua -> M.hlslens.
  keys = require('config.keymaps.plugins').hlslens,
  opts = {},
}
