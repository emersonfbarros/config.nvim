-- Native vim.pack bootstrap, shared spec helpers, PackChanged hooks, and explicit
-- eager-vs-lazy policy table.

local M = {}

M.stats = {}

local loaded_packs = {}
local load_order = 0
local hooks_registered = false
local hooks_group = vim.api.nvim_create_augroup('nvim_pack_hooks', { clear = true })

---@param name string
---@param elapsed_ms number
local function record_load(name, elapsed_ms)
  local stat = M.stats[name]
  if not stat then
    load_order = load_order + 1
    M.stats[name] = { loaded = true, time_ms = elapsed_ms, order = load_order }
  else
    stat.loaded = true
    stat.time_ms = (stat.time_ms or 0) + elapsed_ms
  end
end

--- Expand a GitHub `owner/repo` shorthand into a full HTTPS clone URL.
---@param repo string
---@return string
function M.gh(repo)
  return 'https://github.com/' .. repo
end

--- Authoritative eager-vs-lazy loading policy for every managed plugin.
--- Each plugin module under `lua/config/plugins/**` owns its vim.pack.add(), setup(),
--- keymaps, and lazy trigger matching the policy recorded here.
M.policy = {
  -- Eager: must own startup state before UI/buffers initialize
  ['kanagawa.nvim'] = { policy = 'eager', trigger = 'startup', module = 'config.plugins.ui.colorscheme' },
  ['mini.nvim'] = {
    policy = 'eager',
    trigger = 'startup (mini.icons + devicons mock; other mini.* modules lazy)',
    module = 'config.plugins.ui.mini-icons',
  },
  ['snacks.nvim'] = { policy = 'eager', trigger = 'startup (bigfile, explorer/netrw, notifier, image)', module = 'config.plugins.ui.snacks' },

  -- UI (lazy)
  ['heirline.nvim'] = { policy = 'lazy', trigger = 'UIEnter', module = 'config.plugins.ui.heirline' },
  ['nvim-hlslens'] = { policy = 'lazy', trigger = 'keys (n/N/*/#/g*/g#), CmdlineEnter (/ ?)', module = 'config.plugins.ui.hlslens' },
  ['tiny-cmdline.nvim'] = { policy = 'lazy', trigger = 'UIEnter', module = 'config.plugins.ui.tiny-cmdline' },
  ['tiny-code-action.nvim'] = { policy = 'lazy', trigger = 'keys (<leader>ca)', module = 'config.plugins.ui.tiny-code-actions' },
  ['tiny-inline-diagnostic.nvim'] = {
    policy = 'lazy',
    trigger = 'BufReadPre, BufNewFile (before LspAttach)',
    module = 'config.plugins.ui.tiny-inline-diagnostic',
  },
  ['which-key.nvim'] = { policy = 'lazy', trigger = 'User VeryLazy', module = 'config.plugins.ui.which-key' },

  -- Coding (lazy)
  ['blink.cmp'] = { policy = 'lazy', trigger = 'InsertEnter, CmdlineEnter', module = 'config.plugins.coding.blink-cmp' },
  ['friendly-snippets'] = { policy = 'lazy', trigger = 'dep of blink.cmp / mini.snippets', module = 'config.plugins.coding.blink-cmp' },
  ['conform.nvim'] = {
    policy = 'lazy',
    trigger = 'BufWritePre, cmd ConformInfo, keys (<leader>cf/<leader>cF)',
    module = 'config.plugins.coding.conform',
  },
  ['lazydev.nvim'] = { policy = 'lazy', trigger = 'FileType lua, cmd LazyDev', module = 'config.plugins.coding.lazydev' },
  ['nvim-lspconfig'] = { policy = 'lazy', trigger = 'BufReadPre, BufNewFile', module = 'config.plugins.coding.lspconfig' },
  ['render-markdown.nvim'] = { policy = 'lazy', trigger = 'FileType markdown', module = 'config.plugins.coding.markdown' },
  ['none-ls.nvim'] = { policy = 'lazy', trigger = 'BufReadPre, BufNewFile', module = 'config.plugins.coding.none-ls' },
  ['plenary.nvim'] = { policy = 'lazy', trigger = 'dep of none-ls, neotest, neogit', module = 'config.plugins.coding.none-ls' },
  ['nvim-treesitter'] = {
    policy = 'lazy',
    trigger = 'argc > 0 or BufReadPre/BufNewFile/VeryLazy/TS* cmds',
    module = 'config.plugins.coding.treesitter',
  },
  ['nvim-treesitter-context'] = {
    policy = 'lazy',
    trigger = 'BufReadPre, BufNewFile, keys (<leader>ut)',
    module = 'config.plugins.coding.treesitter',
  },
  ['nvim-treesitter-textobjects'] = { policy = 'lazy', trigger = 'BufReadPre, BufNewFile', module = 'config.plugins.coding.treesitter' },

  -- Editor (lazy)
  ['arrow.nvim'] = { policy = 'lazy', trigger = 'keys (<leader>;, <leader>m)', module = 'config.plugins.editor.arrow' },
  ['coerce.nvim'] = { policy = 'lazy', trigger = 'User VeryLazy', module = 'config.plugins.editor.coerce' },
  ['trouble.nvim'] = { policy = 'lazy', trigger = 'cmd Trouble, keys (<leader>x*, [x, ]x)', module = 'config.plugins.editor.trouble' },

  -- Git (lazy)
  ['codediff.nvim'] = { policy = 'lazy', trigger = 'cmd CodeDiff, keys (<leader>gd), dep of neogit', module = 'config.plugins.git.codediff' },
  ['gitsigns.nvim'] = { policy = 'lazy', trigger = 'BufReadPre, BufNewFile', module = 'config.plugins.git.gitsigns' },
  ['neogit'] = { policy = 'lazy', trigger = 'cmd Neogit, keys (<leader>gg)', module = 'config.plugins.git.neogit' },

  -- Tools (lazy)
  ['vim-dadbod'] = { policy = 'lazy', trigger = 'cmd DB, dep of vim-dadbod-ui', module = 'config.plugins.tools.dadbod' },
  ['vim-dadbod-completion'] = { policy = 'lazy', trigger = 'FileType sql/mysql/plsql', module = 'config.plugins.tools.dadbod' },
  ['vim-dadbod-ui'] = { policy = 'lazy', trigger = 'cmd DBUI/DBUIToggle/DBUIAddConnection/DBUIFindBuffer', module = 'config.plugins.tools.dadbod' },
  ['nvim-dap'] = { policy = 'lazy', trigger = 'keys (<leader>d*)', module = 'config.plugins.tools.dap' },
  ['nvim-dap-go'] = { policy = 'lazy', trigger = 'FileType go + dap/neotest debug', module = 'config.plugins.tools.dap' },
  ['nvim-dap-ui'] = { policy = 'lazy', trigger = 'dep of nvim-dap', module = 'config.plugins.tools.dap' },
  ['nvim-dap-virtual-text'] = { policy = 'lazy', trigger = 'dep of nvim-dap', module = 'config.plugins.tools.dap' },
  ['nvim-nio'] = { policy = 'lazy', trigger = 'dep of nvim-dap-ui, neotest', module = 'config.plugins.tools.dap' },
  ['FixCursorHold.nvim'] = { policy = 'lazy', trigger = 'dep of neotest', module = 'config.plugins.tools.neotest' },
  ['jupynvim'] = {
    policy = 'lazy',
    trigger = 'BufReadCmd/BufNewFile (*.ipynb, jupynvim://*), cmd Jupynvim*',
    module = 'config.plugins.tools.jupynvim',
  },
  ['neotest'] = { policy = 'lazy', trigger = 'keys (<leader>t*)', module = 'config.plugins.tools.neotest' },
  ['neotest-golang'] = { policy = 'lazy', trigger = 'dep of neotest', module = 'config.plugins.tools.neotest' },
  ['neotest-jest'] = { policy = 'lazy', trigger = 'dep of neotest', module = 'config.plugins.tools.neotest' },
  ['nvim-tmux-navigation'] = { policy = 'lazy', trigger = 'keys (<C-h/j/k/l>)', module = 'config.plugins.tools.nvim-tmux-navigation' },
}

local function noop() end

--- Register a PackChanged hook for a specific plugin and action kind(s).
--- Note: hooks that must run on cold lockfile install must be registered before
--- the very first vim.pack.add() call (see M.register_hooks).
---@param plugin_name string
---@param kinds ('install'|'update'|'delete')[]
---@param callback fun(data: vim.event.packchanged.data)
---@param desc? string
function M.on_changed(plugin_name, kinds, callback, desc)
  vim.api.nvim_create_autocmd('PackChanged', {
    group = hooks_group,
    desc = desc,
    callback = function(ev)
      local data = ev.data
      if data.spec.name ~= plugin_name or not vim.tbl_contains(kinds, data.kind) then
        return
      end
      local ok, err = xpcall(callback, debug.traceback, data)
      if not ok then
        vim.notify(('PackChanged hook (%s) failed:\n%s'):format(plugin_name, tostring(err)), vim.log.levels.WARN)
      end
    end,
  })
end

--- Register PackChanged build/install hooks before the very first vim.pack.add() call.
function M.register_hooks()
  if hooks_registered then
    return
  end
  hooks_registered = true

  M.on_changed('nvim-treesitter', { 'install', 'update' }, function()
    M.packadd 'nvim-treesitter'
    pcall(vim.cmd --[[@as function]], 'TSUpdate')
  end, 'Update treesitter parsers')

  M.on_changed('jupynvim', { 'install', 'update' }, function(data)
    local install_file = data.path .. '/lua/jupynvim/install.lua'
    if vim.uv.fs_stat(install_file) then
      local install = dofile(install_file)
      if type(install) == 'table' and type(install.run) == 'function' then
        install.run { dir = data.path }
      end
    end
  end, 'Install jupynvim backend binaries')

  M.on_changed('kanagawa.nvim', { 'update' }, function()
    M.packadd 'kanagawa.nvim'
    pcall(vim.cmd --[[@as function]], 'KanagawaCompile')
  end, 'Recompile kanagawa colorscheme')
end

--- Register plugin spec(s) with vim.pack.
--- Pass `{ lazy = true }` to install and track in the lockfile without running :packadd at startup.
---@param specs (string|vim.pack.Spec)[]
---@param opts? { lazy?: boolean, load?: boolean|fun(plug_data: { spec: vim.pack.Spec, path: string }), confirm?: boolean }
function M.add(specs, opts)
  opts = opts or {}
  local load = opts.lazy and noop or opts.load
  local pack_opts = {
    confirm = opts.confirm == true,
  }
  if load ~= nil then
    pack_opts.load = load
  end
  vim.pack.add(specs, pack_opts)
end

--- Load one or more optional plugins from vim.pack's opt directory idempotently.
---@param names string|string[]
function M.packadd(names)
  local list = type(names) == 'table' and names or { names }
  ---@cast list string[]
  for _, name in ipairs(list) do
    if not loaded_packs[name] then
      loaded_packs[name] = true
      local t0 = vim.uv.hrtime()
      vim.cmd.packadd { vim.fn.escape(name, ' '), magic = { file = false } }
      if vim.v.vim_did_enter == 1 then
        local path = vim.fs.joinpath(vim.fn.stdpath 'data', 'site', 'pack', 'core', 'opt', name)
        local after_paths = vim.fn.glob(path .. '/after/plugin/**/*.{vim,lua}', false, true)
        for _, file in ipairs(after_paths) do
          vim.cmd.source { file, magic = { file = false } }
        end
      end
      record_load(name, (vim.uv.hrtime() - t0) / 1e6)
    end
  end
end

--- Build an idempotent, error-isolated loader that packadds plugin(s) and runs setup_fn once.
---@param names string|string[]
---@param setup_fn? fun()
---@return fun()
function M.loader(names, setup_fn)
  local done = false
  return function()
    if done then
      return
    end
    done = true
    M.packadd(names)
    if setup_fn then
      local label = type(names) == 'table' and table.concat(names, ',') or names
      local primary = type(names) == 'table' and names[#names] or names
      ---@cast primary string
      local t0 = vim.uv.hrtime()
      local ok, err = xpcall(setup_fn, debug.traceback)
      record_load(primary, (vim.uv.hrtime() - t0) / 1e6)
      if not ok then
        vim.notify(('Plugin setup failed (%s):\n%s'):format(label, tostring(err)), vim.log.levels.WARN)
      end
    end
  end
end

--- Disable unused built-in Neovim runtime plugins at startup.
local function disable_builtin_plugins()
  local disabled = {
    '2html_plugin',
    'getscript',
    'getscriptPlugin',
    'gzip',
    'logiPat',
    'netrw',
    'netrwFileHandlers',
    'netrwPlugin',
    'netrwSettings',
    'rrhelper',
    'spellfile_plugin',
    'tar',
    'tarPlugin',
    'tohtml',
    'tutor',
    'vimball',
    'vimballPlugin',
  }
  for _, plugin in ipairs(disabled) do
    vim.g['loaded_' .. plugin] = 1
  end
end

--- Ordered plugin modules: eager core UI/tools first, then lazy groups.
local plugin_modules = {
  -- Eager core
  'config.plugins.ui.colorscheme',
  'config.plugins.ui.mini-icons',
  'config.plugins.ui.snacks',

  -- UI (lazy)
  'config.plugins.ui.heirline',
  'config.plugins.ui.hlslens',
  'config.plugins.ui.mini-cmdline',
  'config.plugins.ui.mini-hipatterns',
  'config.plugins.ui.mini-misc',
  'config.plugins.ui.mini-trailspace',
  'config.plugins.ui.tiny-cmdline',
  'config.plugins.ui.tiny-code-actions',
  'config.plugins.ui.tiny-inline-diagnostic',
  'config.plugins.ui.which-key',

  -- Coding (lazy)
  'config.plugins.coding.treesitter',
  'config.plugins.coding.blink-cmp',
  'config.plugins.coding.lspconfig',
  'config.plugins.coding.conform',
  'config.plugins.coding.lazydev',
  'config.plugins.coding.markdown',
  'config.plugins.coding.none-ls',

  -- Editor (lazy)
  'config.plugins.editor.arrow',
  'config.plugins.editor.coerce',
  'config.plugins.editor.mini-align',
  'config.plugins.editor.mini-splitjoin',
  'config.plugins.editor.surround',
  'config.plugins.editor.trouble',

  -- Git (lazy)
  'config.plugins.git.gitsigns',
  'config.plugins.git.codediff',
  'config.plugins.git.neogit',

  -- Tools (lazy)
  'config.plugins.tools.dadbod',
  'config.plugins.tools.dap',
  'config.plugins.tools.jupynvim',
  'config.plugins.tools.neotest',
  'config.plugins.tools.nvim-tmux-navigation',
}

function M.setup()
  disable_builtin_plugins()
  M.register_hooks()

  local eager_by_module = {}
  for name, info in pairs(M.policy) do
    if info.policy == 'eager' then
      eager_by_module[info.module] = name
    end
  end

  for _, mod in ipairs(plugin_modules) do
    local t0 = vim.uv.hrtime()
    local ok, err = xpcall(require, debug.traceback, mod)
    local elapsed_ms = (vim.uv.hrtime() - t0) / 1e6
    if not ok then
      vim.notify(('Failed loading plugin module `%s`:\n%s'):format(mod, tostring(err)), vim.log.levels.WARN)
    elseif eager_by_module[mod] then
      record_load(eager_by_module[mod], elapsed_ms)
    end
  end

  vim.api.nvim_create_user_command('PackStatus', function()
    require('config.pack-status').open()
  end, { desc = 'Show vim.pack plugin loading status and timings' })
end

return M
