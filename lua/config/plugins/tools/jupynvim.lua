local pack = require 'config.pack'

-- Eager: BufReadCmd *.ipynb must be registered before opening a notebook.
pack.add { pack.gh 'sheng-tse/jupynvim' }

require('jupynvim').setup {
  log_level = 'info',
  -- Kitty Unicode placeholder protocol: required inside tmux and keeps plots anchored on scroll
  image_renderer = 'placeholder',
  image_rows = 16,
  image_cols = 48,
  -- Auto-detect project .venv (uv) walking up from the notebook's directory
  auto_venv = true,
  -- Leave snacks.nvim global mappings untouched (disable remote SSH dispatch key wrappers)
  explorer_keys = {},
  explorer_cwd_keys = {},
  terminal_keys = {},
  pick_keys = {
    files = {},
    grep = {},
  },
}

-- Disable mini.trailspace in notebook buffers so output padding isn't highlighted
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
  group = vim.api.nvim_create_augroup('jupynvim_buffer_tweaks', { clear = true }),
  callback = function(ev)
    if vim.b[ev.buf].jupynvim_filetype ~= nil then
      vim.b[ev.buf].minitrailspace_disable = true
    end
  end,
})
