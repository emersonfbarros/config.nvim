-- Lazyload queues and trigger helpers for vim.pack.
--
-- Modeled on Fredrik Averpil's on_vim_enter / on_override pattern, extended with
-- explicit trigger helpers for User VeryLazy, autocmd events, filetypes, commands,
-- and keymap stubs.

local M = {}

local vim_enter_queue = {}
local override_queue = {}
local very_lazy_fired = false

---@param queue { fn: fun(), sync: boolean }[]
local function drain(queue)
  for _, entry in ipairs(queue) do
    if not entry.sync then
      vim.schedule(entry.fn)
    end
  end
  for _, entry in ipairs(queue) do
    if entry.sync then
      entry.fn()
    end
  end
end

local function drain_override()
  if not override_queue then
    return
  end
  for _, entry in ipairs(override_queue) do
    vim.schedule(function()
      local ok, err = pcall(entry.fn)
      if not ok then
        vim.notify(('.nvim.lua override error:\n%s'):format(err), vim.log.levels.ERROR)
      end
    end)
  end
  override_queue = nil
end

vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    drain(vim_enter_queue)
    vim_enter_queue = nil
    drain_override()
    vim.schedule(function()
      very_lazy_fired = true
      vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy', modeline = false })
    end)
  end,
})

--- Run at VimEnter. Async by default; pass { sync = true } to run synchronously.
---@param fn fun()
---@param opts? { sync?: boolean }
function M.on_vim_enter(fn, opts)
  local sync = opts and opts.sync or false
  if vim_enter_queue then
    table.insert(vim_enter_queue, { fn = fn, sync = sync })
  elseif sync then
    fn()
  else
    vim.schedule(fn)
  end
end

--- Run after all on_vim_enter callbacks (for .nvim.lua / project-local overrides).
---@param fn fun()
function M.on_override(fn)
  if override_queue then
    table.insert(override_queue, { fn = fn })
  else
    vim.schedule(fn)
  end
end

--- Run once when User VeryLazy fires (scheduled after VimEnter).
---@param fn fun()
function M.on_very_lazy(fn)
  if very_lazy_fired then
    vim.schedule(fn)
    return
  end
  vim.api.nvim_create_autocmd('User', {
    pattern = 'VeryLazy',
    once = true,
    callback = fn,
  })
end

--- Run once on the specified autocmd event(s).
---@param events string|string[]
---@param fn fun(ev: vim.api.keyset.create_autocmd.callback_args)
---@param opts? { pattern?: string|string[] }
function M.on_event(events, fn, opts)
  vim.api.nvim_create_autocmd(events, {
    pattern = opts and opts.pattern or nil,
    once = true,
    callback = fn,
  })
end

--- Run once when any of the given filetypes is entered.
---@param ft string|string[]
---@param fn fun(ev: vim.api.keyset.create_autocmd.callback_args)
function M.on_ft(ft, fn)
  M.on_event('FileType', fn, { pattern = ft })
end

--- Register stub user commands that load the plugin and replay the command on first use.
---@param cmds string|string[]
---@param load_fn fun()
function M.on_cmd(cmds, load_fn)
  local list = type(cmds) == 'table' and cmds or { cmds }
  local function clear_stubs()
    for _, name in ipairs(list) do
      pcall(vim.api.nvim_del_user_command, name)
    end
  end

  for _, name in ipairs(list) do
    vim.api.nvim_create_user_command(name, function(cmd_opts)
      clear_stubs()
      load_fn()
      local range = ''
      if cmd_opts.range == 1 then
        range = tostring(cmd_opts.line1)
      elseif cmd_opts.range == 2 then
        range = ('%d,%d'):format(cmd_opts.line1, cmd_opts.line2)
      end
      local bang = cmd_opts.bang and '!' or ''
      local args = cmd_opts.args ~= '' and (' ' .. cmd_opts.args) or ''
      vim.cmd(('%s%s%s%s'):format(range, name, bang, args))
    end, {
      nargs = '*',
      range = true,
      bang = true,
      complete = function(arg_lead, cmd_line, cursor_pos)
        clear_stubs()
        load_fn()
        return vim.fn.getcompletion(cmd_line:sub(1, cursor_pos), 'cmdline')
      end,
    })
  end
end

---@class LazyKeySpec
---@field [1] string lhs
---@field [2]? string|fun() rhs (nil means the plugin registers the mapping during setup)
---@field mode? string|string[]
---@field desc? string
---@field silent? boolean
---@field remap? boolean
---@field expr? boolean

--- Register keymap stubs that trigger load_fn on first press.
--- When rhs is nil, deletes all stubs, loads the plugin, and replays the key sequence.
---@param keys LazyKeySpec[]
---@param load_fn fun()
function M.on_keys(keys, load_fn)
  local stub_entries = {}

  local function clear_nil_stubs()
    for _, entry in ipairs(stub_entries) do
      pcall(vim.keymap.del, entry.mode, entry.lhs)
    end
    stub_entries = {}
  end

  for _, key in ipairs(keys) do
    local lhs = key[1]
    local rhs = key[2]
    local mode = key.mode or 'n'
    local map_opts = {
      desc = key.desc,
      silent = key.silent ~= false,
      remap = key.remap,
    }

    if type(rhs) == 'function' then
      vim.keymap.set(mode, lhs, function()
        load_fn()
        return rhs()
      end, map_opts)
    elseif type(rhs) == 'string' then
      vim.keymap.set(mode, lhs, function()
        load_fn()
        local keys_to_feed = vim.api.nvim_replace_termcodes(rhs, true, false, true)
        vim.api.nvim_feedkeys(keys_to_feed, 'n', false)
      end, map_opts)
    else
      table.insert(stub_entries, { mode = mode, lhs = lhs })
      vim.keymap.set(mode, lhs, function()
        clear_nil_stubs()
        load_fn()
        local keys_to_feed = vim.api.nvim_replace_termcodes(lhs, true, false, true)
        vim.api.nvim_feedkeys(keys_to_feed, 'm', false)
      end, map_opts)
    end
  end
end

return M
