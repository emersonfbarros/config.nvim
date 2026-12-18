local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

local M = {}

pack.add({
  { src = pack.gh 'nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = pack.gh 'nvim-treesitter/nvim-treesitter-context' },
  { src = pack.gh 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}, { lazy = true })

local attempted_installs = {}

--- Start (and auto-install if needed) treesitter highlighting for a buffer.
---@param bufnr number
local function start_treesitter(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if vim.bo[bufnr].buftype ~= '' then
    return
  end

  local filetype = vim.bo[bufnr].filetype
  if filetype == '' then
    return
  end

  -- Disable highlighting on very large files (> 100 KB)
  local ok_stat, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(bufnr))
  if ok_stat and stats and stats.size > 100 * 1024 then
    return
  end

  local parser_name = vim.treesitter.language.get_lang(filetype)
  if not parser_name then
    return
  end

  if pcall(vim.treesitter.start, bufnr, parser_name) then
    return
  end

  -- Check if parser is installable via nvim-treesitter
  local ok_parsers, parser_configs = pcall(require, 'nvim-treesitter.parsers')
  if not ok_parsers or not parser_configs[parser_name] then
    return
  end

  if attempted_installs[parser_name] then
    return
  end
  attempted_installs[parser_name] = true

  local ok_install = pcall(function()
    require('nvim-treesitter').install({ parser_name }):wait(30000)
  end)
  if ok_install and pcall(vim.treesitter.start, bufnr, parser_name) then
    vim.notify('Installed parser: ' .. parser_name, vim.log.levels.INFO, { title = 'Treesitter' })
  end
end

M.load = pack.loader('nvim-treesitter', function()
  local group = vim.api.nvim_create_augroup('nvim-treesitter-auto', { clear = true })

  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    callback = function(event)
      start_treesitter(event.buf)
    end,
  })

  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = group,
    callback = function(event)
      start_treesitter(event.buf)
    end,
  })

  -- Default folding
  vim.opt.foldmethod = 'expr'
  vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

  -- Ensure current buffer gets treesitter if already loaded
  start_treesitter(vim.api.nvim_get_current_buf())
end)

local load_context = pack.loader({ 'nvim-treesitter', 'nvim-treesitter-context' }, function()
  require('treesitter-context').setup {
    max_lines = 3,
    multiline_threshold = 1,
  }
end)

local load_textobjects = pack.loader({ 'nvim-treesitter', 'nvim-treesitter-textobjects' }, function()
  require('nvim-treesitter-textobjects').setup {
    move = {
      set_jumps = true,
    },
    select = {
      lookahead = true,
      selection_modes = {
        ['@parameter.outer'] = 'v',
        ['@function.outer'] = 'V',
        ['@class.outer'] = '<C-v>',
      },
      include_surrounding_whitespace = false,
    },
  }

  local move = require 'nvim-treesitter-textobjects.move'
  local select = require 'nvim-treesitter-textobjects.select'
  local ts_repeat = require 'nvim-treesitter-textobjects.repeatable_move'

  local map = vim.keymap.set
  local nxo = { 'n', 'x', 'o' }
  local xo = { 'x', 'o' }

  local function map_move(modes, lhs, fn, query, group, desc)
    map(modes, lhs, function()
      fn(query, group)
    end, { desc = desc })
  end

  local function map_select(modes, lhs, query, group, desc)
    map(modes, lhs, function()
      select.select_textobject(query, group)
    end, { desc = desc })
  end

  -- Next/Previous function
  map_move(nxo, ']m', move.goto_next_start, '@function.outer', 'textobjects', 'Next function start')
  map_move(nxo, ']M', move.goto_next_end, '@function.outer', 'textobjects', 'Next function end')
  map_move(nxo, '[m', move.goto_previous_start, '@function.outer', 'textobjects', 'Prev function start')
  map_move(nxo, '[M', move.goto_previous_end, '@function.outer', 'textobjects', 'Prev function end')

  -- Next/Previous class
  map_move(nxo, ']]', move.goto_next_start, '@class.outer', 'textobjects', 'Next class start')
  map_move(nxo, '][', move.goto_next_end, '@class.outer', 'textobjects', 'Next class end')
  map_move(nxo, '[[', move.goto_previous_start, '@class.outer', 'textobjects', 'Prev class start')
  map_move(nxo, '[]', move.goto_previous_end, '@class.outer', 'textobjects', 'Prev class end')

  -- Other movements
  map_move(nxo, ']o', move.goto_next_start, { '@loop.inner', '@loop.outer' }, 'textobjects', 'Next loop')
  map_move(nxo, '[o', move.goto_previous_start, { '@loop.inner', '@loop.outer' }, 'textobjects', 'Prev loop')
  map_move(nxo, ']s', move.goto_next_start, '@local.scope', 'locals', 'Next scope')
  map_move(nxo, '[s', move.goto_previous_start, '@local.scope', 'locals', 'Prev scope')
  map_move(nxo, ']a', move.goto_next_start, '@parameter.outer', 'textobjects', 'Next argument')
  map_move(nxo, '[a', move.goto_previous_start, '@parameter.outer', 'textobjects', 'Prev argument')

  -- Text object selections
  map_select(xo, 'af', '@function.outer', 'textobjects', 'Around function')
  map_select(xo, 'if', '@function.inner', 'textobjects', 'Inside function')
  map_select(xo, 'ac', '@class.outer', 'textobjects', 'Around class')
  map_select(xo, 'ic', '@class.inner', 'textobjects', 'Inside class')
  map_select(xo, 'aa', '@parameter.outer', 'textobjects', 'Around argument')
  map_select(xo, 'ia', '@parameter.inner', 'textobjects', 'Inside argument')
  map_select(xo, 'ai', '@conditional.outer', 'textobjects', 'Around conditional')
  map_select(xo, 'ii', '@conditional.inner', 'textobjects', 'Inside conditional')
  map_select(xo, 'al', '@loop.outer', 'textobjects', 'Around loop')
  map_select(xo, 'il', '@loop.inner', 'textobjects', 'Inside loop')

  -- Repeatable movements with ; and ,
  map(nxo, ';', ts_repeat.repeat_last_move_next, { desc = 'Repeat last move (next)' })
  map(nxo, ',', ts_repeat.repeat_last_move_previous, { desc = 'Repeat last move (prev)' })

  -- Make builtin f, F, t, T also repeatable
  map(nxo, 'f', ts_repeat.builtin_f_expr, { expr = true, desc = 'Find char forward' })
  map(nxo, 'F', ts_repeat.builtin_F_expr, { expr = true, desc = 'Find char backward' })
  map(nxo, 't', ts_repeat.builtin_t_expr, { expr = true, desc = 'Till char forward' })
  map(nxo, 'T', ts_repeat.builtin_T_expr, { expr = true, desc = 'Till char backward' })
end)

-- Load treesitter early when opening files from the command line
if vim.fn.argc(-1) > 0 then
  M.load()
else
  lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, M.load)
  lazyload.on_very_lazy(M.load)
end

lazyload.on_cmd({ 'TSUpdate', 'TSInstall', 'TSUninstall', 'TSModuleInfo' }, M.load)
lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load_context)
lazyload.on_keys({
  {
    '<leader>ut',
    function()
      require('treesitter-context').toggle()
    end,
    desc = 'Toggle Treesitter Context',
  },
}, load_context)
lazyload.on_event({ 'BufReadPre', 'BufNewFile' }, load_textobjects)

return M
