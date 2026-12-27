-- Live inspector for vim.pack eager/lazy plugin state and load timings (:PackStatus).

local M = {}

local ns = vim.api.nvim_create_namespace 'nvim_pack_status'

---@return table<string, boolean>
local function runtimepath_set()
  local set = {}
  for _, dir in ipairs(vim.api.nvim_list_runtime_paths()) do
    set[dir] = true
  end
  return set
end

---@param text string
---@param width integer
---@return string
local function pad(text, width)
  local len = vim.fn.strdisplaywidth(text)
  if len >= width then
    return text
  end
  return text .. string.rep(' ', width - len)
end

---@return string[], { line: integer, col: integer, end_col: integer, hl: string }[]
function M.build_lines()
  local pack = require 'config.pack'
  local rtp = runtimepath_set()
  local installed = vim.pack.get(nil, { info = false })

  local loaded = {}
  local pending = {}
  local total_ms = 0

  for _, item in ipairs(installed) do
    local name = item.spec.name
    local policy = pack.policy[name] or { policy = 'unknown', trigger = 'unlisted', module = '' }
    local stat = pack.stats[name]
    local is_loaded = rtp[item.path] == true or (stat ~= nil and stat.loaded == true)

    local entry = {
      name = name,
      policy = policy.policy,
      trigger = policy.trigger,
      time_ms = stat and stat.time_ms or nil,
      order = stat and stat.order or math.huge,
      loaded = is_loaded,
    }

    if is_loaded then
      total_ms = total_ms + (entry.time_ms or 0)
      table.insert(loaded, entry)
    else
      table.insert(pending, entry)
    end
  end

  table.sort(loaded, function(a, b)
    if a.order ~= b.order then
      return a.order < b.order
    end
    return a.name < b.name
  end)

  table.sort(pending, function(a, b)
    return a.name < b.name
  end)

  local name_w = 24
  for _, list in ipairs { loaded, pending } do
    for _, item in ipairs(list) do
      name_w = math.max(name_w, #item.name + 2)
    end
  end

  local lines = {}
  local highlights = {}

  local function add_line(text, hls)
    table.insert(lines, text)
    local lnum = #lines - 1
    if hls then
      for _, h in ipairs(hls) do
        table.insert(highlights, { line = lnum, col = h[1], end_col = h[2], hl = h[3] })
      end
    end
  end

  local summary = (' vim.pack — %d plugins | %d loaded (%.2f ms) | %d pending   [r: refresh, q: close]'):format(
    #installed,
    #loaded,
    total_ms,
    #pending
  )
  add_line(summary, { { 0, #summary, 'Title' } })
  add_line ''

  local function add_section(title, items, is_loaded_section)
    local header = (' %s (%d)'):format(title, #items)
    add_line(header, { { 0, #header, is_loaded_section and 'DiagnosticOk' or 'Comment' } })

    local col_hdr = ('   %s %s %s %s'):format(pad('Plugin', name_w), pad('Policy', 7), pad('Time', 9), 'Trigger')
    add_line(col_hdr, { { 0, #col_hdr, 'Comment' } })

    for _, item in ipairs(items) do
      local icon = is_loaded_section and '●' or '○'
      local time_str = item.time_ms and ('%6.2f ms'):format(item.time_ms) or '        —'
      local prefix = ' ' .. icon .. ' '
      local name_col = pad(item.name, name_w)
      local policy_col = pad(item.policy, 7)
      local line = prefix .. name_col .. ' ' .. policy_col .. ' ' .. time_str .. ' ' .. item.trigger

      local p_end = #prefix
      local n_end = p_end + #name_col
      local pol_start = n_end + 1
      local pol_end = pol_start + #policy_col
      local t_start = pol_end + 1
      local t_end = t_start + #time_str
      local trig_start = t_end + 1

      add_line(line, {
        { 1, p_end, is_loaded_section and 'DiagnosticOk' or 'Comment' },
        { p_end, n_end, is_loaded_section and 'Normal' or 'Comment' },
        { pol_start, pol_end, item.policy == 'eager' and 'DiagnosticWarn' or 'Type' },
        { t_start, t_end, item.time_ms and 'Number' or 'Comment' },
        { trig_start, #line, 'Comment' },
      })
    end
  end

  add_section('Loaded', loaded, true)
  add_line ''
  add_section('Pending', pending, false)

  return lines, highlights
end

---@param buf integer
local function render(buf)
  local lines, highlights = M.build_lines()
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, h in ipairs(highlights) do
    vim.api.nvim_buf_set_extmark(buf, ns, h.line, h.col, {
      end_col = h.end_col,
      hl_group = h.hl,
    })
  end
  return lines
end

function M.open()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = 'pack-status'

  local lines = render(buf)

  local max_line = 60
  for _, l in ipairs(lines) do
    max_line = math.max(max_line, vim.fn.strdisplaywidth(l) + 2)
  end

  local width = math.min(max_line, math.floor(vim.o.columns * 0.9), 130)
  local height = math.min(#lines + 1, math.floor(vim.o.lines * 0.85))
  local row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1)
  local col = math.max(0, math.floor((vim.o.columns - width) / 2))

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = row,
    col = col,
    style = 'minimal',
    border = 'rounded',
    title = ' PackStatus ',
    title_pos = 'center',
  })

  vim.wo[win].cursorline = true
  vim.wo[win].wrap = false

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  vim.keymap.set('n', 'q', close, { buffer = buf, silent = true, desc = 'Close PackStatus' })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, silent = true, desc = 'Close PackStatus' })
  vim.keymap.set('n', 'r', function()
    if vim.api.nvim_buf_is_valid(buf) then
      render(buf)
    end
  end, { buffer = buf, silent = true, desc = 'Refresh PackStatus' })
end

return M
