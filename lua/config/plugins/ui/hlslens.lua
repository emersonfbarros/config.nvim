local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'kevinhwang91/nvim-hlslens' }, { lazy = true })

local load = pack.loader('nvim-hlslens', function()
  require('hlslens').setup {}
end)

lazyload.on_event('CmdlineEnter', load, { pattern = { '/', '?' } })

local function search_cmd(cmd)
  local ok, err = pcall(vim.cmd --[[@as function]], cmd)
  if not ok then
    vim.notify(err:gsub('^Vim%(%w+%):', ''), vim.log.levels.WARN)
    return
  end
  require('hlslens').start()
end

lazyload.on_keys({
  {
    'n',
    function()
      search_cmd('normal! ' .. vim.v.count1 .. 'n')
    end,
    desc = 'Next match (hlslens)',
  },
  {
    'N',
    function()
      search_cmd('normal! ' .. vim.v.count1 .. 'N')
    end,
    desc = 'Previous match (hlslens)',
  },
  {
    '*',
    function()
      search_cmd 'normal! *'
    end,
    desc = 'Search word under cursor (hlslens)',
  },
  {
    '#',
    function()
      search_cmd 'normal! #'
    end,
    desc = 'Search word backward (hlslens)',
  },
  {
    'g*',
    function()
      search_cmd 'normal! g*'
    end,
    desc = 'Search partial word (hlslens)',
  },
  {
    'g#',
    function()
      search_cmd 'normal! g#'
    end,
    desc = 'Search partial word backward (hlslens)',
  },
}, load)
