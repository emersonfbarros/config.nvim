local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add { pack.gh 'folke/snacks.nvim' }

local function is_kitty()
  local term = vim.env.TERM or ''
  return vim.env.KITTY_PID ~= nil or vim.env.KITTY_WINDOW_ID ~= nil or term:find('kitty', 1, true) ~= nil
end

local kitty_detected = is_kitty()
local has_magick = vim.fn.executable 'magick' == 1

require('snacks').setup {
  bigfile = { enabled = true },
  bufdelete = { enabled = true },
  dashboard = { enabled = false },
  dim = { enabled = false },
  explorer = { enabled = true, replace_netrw = true },
  image = {
    enabled = kitty_detected,
    doc = {
      enabled = true,
      inline = true,
      float = true,
    },
  },
  indent = {
    enabled = true,
    animate = { enabled = false },
    filter = function(buf)
      local exclude = {
        'help',
        'alpha',
        'dashboard',
        'neo-tree',
        'Trouble',
        'trouble',
        'mason',
        'notify',
        'toggleterm',
        'lazyterm',
        'lspinfo',
        'TelescopePrompt',
        'TelescopeResults',
        'dbout',
        'nvim-pack',
      }
      if vim.tbl_contains(exclude, vim.bo[buf].filetype) then
        return false
      end
      return vim.g.snacks_indent ~= false and vim.b[buf].snacks_indent ~= false and vim.bo[buf].buftype == ''
    end,
  },
  input = { enabled = true },
  notifier = {
    enabled = true,
    timeout = 3000,
  },
  picker = {
    enabled = true,
    actions = {
      trouble_open = function(...)
        require('config.plugins.editor.trouble').load()
        return require('trouble.sources.snacks').actions.trouble_open.action(...)
      end,
    },
    layouts = {
      default = {
        layout = {
          box = 'horizontal',
          width = 0.94,
          min_width = 126,
          height = 0.86,
          {
            box = 'vertical',
            border = 'single',
            title = '{title} {live} {flags}',
            { win = 'input', height = 1, border = 'bottom' },
            { win = 'list', border = 'none' },
          },
          { win = 'preview', title = '{preview}', border = 'single', width = 0.44 },
        },
      },
      select = { layout = { border = 'single' } },
    },
    formatters = {
      file = {
        filename_first = true,
        truncate = 80,
      },
    },
    matcher = {
      frecency = true,
    },
    sources = { explorer = { layout = { layout = { width = 54 } } } },
    win = {
      input = {
        keys = {
          ['<C-t>'] = { 'trouble_open', mode = { 'n', 'i' } },
        },
      },
    },
  },
  quickfile = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = false },
  statuscolumn = { enabled = true },
  terminal = { enabled = true },
  styles = {
    input = { border = 'single' },
    notification = { border = 'single' },
    notification_history = { border = 'single' },
    scratch = { width = 174, height = 32, border = 'single' },
    terminal = { border = 'single' },
  },
  words = { enabled = true },
}

-- Notify gracefully once when opening markdown in Kitty without ImageMagick (`magick`).
if kitty_detected and not has_magick then
  lazyload.on_ft('markdown', function()
    vim.notify(
      'snacks.image: Kitty detected, but `magick` (ImageMagick) is not installed; non-PNG/resized inline images require ImageMagick.',
      vim.log.levels.INFO,
      { title = 'snacks.image' }
    )
  end)
end

-- Toggles (registered on VeryLazy so which-key picks them up cleanly)
lazyload.on_very_lazy(function()
  Snacks.toggle.option('spell', { name = 'Spelling' }):map '<leader>us'
  Snacks.toggle.option('wrap', { name = 'Wrap' }):map '<leader>uw'
  Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map '<leader>ur'
  Snacks.toggle.line_number():map '<leader>ul'
  Snacks.toggle.treesitter():map '<leader>uT'
  Snacks.toggle.inlay_hints():map '<leader>uh'
  Snacks.toggle.diagnostics():map '<leader>ud'
  Snacks.toggle.indent():map '<leader>ui'
  Snacks.toggle.option('conceallevel', { off = 0, on = 2, name = 'Conceal' }):map '<leader>uc'
  Snacks.toggle.option('background', { off = 'light', on = 'dark', name = 'Dark Background' }):map '<leader>ub'
end)

-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │                              Keymaps                                     │
-- ╰──────────────────────────────────────────────────────────────────────────╯

local map = vim.keymap.set

-- Buffers
map('n', '<leader><leader>', function()
  Snacks.picker.buffers()
end, { desc = 'Find buffers' })
map('n', '<leader>bd', function()
  Snacks.bufdelete()
end, { desc = 'Delete buffer' })
map('n', '<leader>bD', function()
  Snacks.bufdelete.all()
end, { desc = 'Delete all buffers' })
map('n', '<leader>bo', function()
  Snacks.bufdelete.other()
end, { desc = 'Delete other buffers' })

-- Explorer (single file-explorer provider; also maps legacy mini.files keys)
map('n', '<leader>e', function()
  Snacks.explorer.open()
end, { desc = 'File Explorer' })
map('n', '<leader>E', function()
  Snacks.explorer.reveal()
end, { desc = 'File Explorer (reveal current file)' })
map('n', '<leader>fm', function()
  Snacks.explorer.open()
end, { desc = 'File Explorer (root)' })
map('n', '<leader>fM', function()
  Snacks.explorer.reveal()
end, { desc = 'File Explorer (current file)' })

-- Git
map('n', '<leader>gB', function()
  Snacks.picker.git_branches()
end, { desc = 'Git Branches' })
map('n', '<leader>gb', function()
  Snacks.gitbrowse.open()
end, { desc = 'Git Browse' })
map('n', '<leader>gc', function()
  Snacks.picker.git_diff()
end, { desc = 'Git Diff (changes)' })
map('n', '<leader>gf', function()
  Snacks.picker.git_files()
end, { desc = 'Git Files' })
map('n', '<leader>gl', function()
  Snacks.picker.git_log()
end, { desc = 'Git Log' })
map('n', '<leader>gL', function()
  Snacks.picker.git_log_line()
end, { desc = 'Git Log (line)' })
map('n', '<leader>gs', function()
  Snacks.picker.git_status()
end, { desc = 'Git Status' })
map('n', '<leader>gS', function()
  Snacks.picker.git_stash()
end, { desc = 'Git Stash' })

-- Copy GitHub permalink
map({ 'n', 'x' }, '<leader>l', function()
  if vim.fn.executable 'gh' ~= 1 then
    vim.notify('gh CLI not found in PATH', vim.log.levels.WARN)
    return
  end

  local git_check = vim.fn.system 'git rev-parse --is-inside-work-tree 2>/dev/null'
  if not git_check:find 'true' then
    vim.notify('Not a git repository', vim.log.levels.WARN)
    return
  end

  Snacks.gitbrowse {
    open = function(url)
      vim.fn.setreg('+', url)
    end,
    notify = true,
  }
end, { desc = 'Copy GitHub permalink' })

-- GitHub (requires gh CLI)
map('n', '<leader>Gi', function()
  Snacks.picker.gh_issue()
end, { desc = 'GitHub Issues' })
map('n', '<leader>Gp', function()
  Snacks.picker.gh_pr()
end, { desc = 'GitHub Pull Requests' })
map('n', '<leader>Ga', function()
  Snacks.picker.gh_actions()
end, { desc = 'GitHub PR Actions' })
map('n', '<leader>Gd', function()
  Snacks.picker.gh_diff()
end, { desc = 'GitHub PR Diff' })

-- Scratch
map('n', '<leader>.', function()
  Snacks.scratch()
end, { desc = 'Toggle Scratch Buffer' })
map('n', '<leader>S', function()
  Snacks.scratch.select()
end, { desc = 'Select Scratch Buffer' })

-- Terminal
map({ 'n', 't' }, '<c-/>', function()
  Snacks.terminal.toggle()
end, { desc = 'Toggle Terminal' })
map({ 'n', 't' }, '<leader>fT', function()
  Snacks.terminal.toggle(nil, { win = { style = 'float' } })
end, { desc = 'Floating Terminal' })

-- Search/Find
map('n', '<leader>/', function()
  Snacks.picker.lines()
end, { desc = 'Buffer Lines' })
map('n', '<leader>:', function()
  Snacks.picker.command_history()
end, { desc = 'Command History' })
map('n', '<leader>ff', function()
  Snacks.picker.files()
end, { desc = 'Find Files' })
map('n', '<leader>fr', function()
  Snacks.picker.recent()
end, { desc = 'Recent Files' })
map('n', '<leader>s/', function()
  Snacks.picker.grep_buffers()
end, { desc = 'Grep Open Buffers' })
map('n', '<leader>s"', function()
  Snacks.picker.registers()
end, { desc = 'Registers' })
map('n', '<leader>sa', function()
  Snacks.picker.autocmds()
end, { desc = 'Autocmds' })
map('n', '<leader>sb', function()
  Snacks.picker.lines()
end, { desc = 'Buffer Lines' })
map('n', '<leader>sc', function()
  Snacks.picker.command_history()
end, { desc = 'Command History' })
map('n', '<leader>sC', function()
  Snacks.picker.commands()
end, { desc = 'Commands' })
map('n', '<leader>sd', function()
  Snacks.picker.diagnostics_buffer()
end, { desc = 'Buffer Diagnostics' })
map('n', '<leader>sD', function()
  Snacks.picker.diagnostics()
end, { desc = 'Workspace Diagnostics' })
map('n', '<leader>sf', function()
  Snacks.picker.files()
end, { desc = 'Find Files' })
map('n', '<leader>sg', function()
  Snacks.picker.grep()
end, { desc = 'Grep' })
map('n', '<leader>sh', function()
  Snacks.picker.help()
end, { desc = 'Help Pages' })
map('n', '<leader>sH', function()
  Snacks.picker.highlights()
end, { desc = 'Highlights' })
map('n', '<leader>sj', function()
  Snacks.picker.jumps()
end, { desc = 'Jump List' })
map('n', '<leader>sk', function()
  Snacks.picker.keymaps()
end, { desc = 'Keymaps' })
map('n', '<leader>sl', function()
  Snacks.picker.loclist()
end, { desc = 'Location List' })
map('n', '<leader>sm', function()
  Snacks.picker.marks()
end, { desc = 'Marks' })
map('n', '<leader>sM', function()
  Snacks.picker.man()
end, { desc = 'Man Pages' })
map('n', '<leader>so', function()
  Snacks.picker.vim_options()
end, { desc = 'Vim Options' })
map('n', '<leader>sq', function()
  Snacks.picker.qflist()
end, { desc = 'Quickfix List' })
map('n', '<leader>sR', function()
  Snacks.picker.resume()
end, { desc = 'Resume Last Picker' })
map('n', '<leader>ss', function()
  Snacks.picker.lsp_symbols()
end, { desc = 'LSP Symbols' })
map('n', '<leader>sS', function()
  Snacks.picker.lsp_workspace_symbols()
end, { desc = 'LSP Workspace Symbols' })
map('n', '<leader>su', function()
  Snacks.picker.undo()
end, { desc = 'Undo History' })
map({ 'n', 'x' }, '<leader>sw', function()
  Snacks.picker.grep_word()
end, { desc = 'Grep Word' })

-- Notifications
map('n', '<leader>un', function()
  Snacks.notifier.hide()
end, { desc = 'Dismiss Notifications' })
map('n', '<leader>nh', function()
  Snacks.picker.notifications()
end, { desc = 'Notification History' })
