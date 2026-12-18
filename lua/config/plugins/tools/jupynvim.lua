return {
  'sheng-tse/jupynvim',
  lazy = false, -- Required: defaults.lazy = true in lazy.lua, and BufReadCmd *.ipynb must be registered before opening a notebook
  build = function(plugin)
    local install = assert(loadfile(plugin.dir .. '/lua/jupynvim/install.lua'))()
    install.run(plugin)
  end,
  config = function()
    require('jupynvim').setup {
      log_level = 'info',
      -- Kitty Unicode placeholder protocol: required inside tmux and keeps plots anchored on scroll
      -- image_renderer = 'placeholder',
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
      -- Uncomment below if you prefer nvim-tmux-navigation over jupynvim's <C-j>/<C-k> source<->output hop:
      -- keymaps = {
      --   enter_output_dn = false,
      --   enter_output_up = false,
      -- },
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
  end,
}
