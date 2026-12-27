local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'sheng-tse/jupynvim' }, { lazy = true })

local stub_group = vim.api.nvim_create_augroup('jupynvim_lazyload', { clear = true })

local load = pack.loader('jupynvim', function()
  pcall(vim.api.nvim_del_augroup_by_id, stub_group)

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
end)

local function on_notebook_open(ev)
  load()
  vim.api.nvim_exec_autocmds(ev.event, {
    group = 'JupynvimDispatch',
    buffer = ev.buf,
    modeline = false,
  })
end

vim.api.nvim_create_autocmd('BufReadCmd', {
  group = stub_group,
  pattern = { '*.ipynb', 'jupynvim://*' },
  callback = on_notebook_open,
})

vim.api.nvim_create_autocmd('BufNewFile', {
  group = stub_group,
  pattern = { '*.ipynb' },
  callback = on_notebook_open,
})

lazyload.on_cmd({
  'JupynvimConnect',
  'JupynvimEdit',
  'JupynvimExplorer',
  'JupynvimGrep',
  'JupynvimInstall',
  'JupynvimOpen',
  'JupynvimOpenRemote',
  'JupynvimTerm',
  'JupynvimWeb',
}, load)
