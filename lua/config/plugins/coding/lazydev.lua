local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'folke/lazydev.nvim' }, { lazy = true })

local load = pack.loader('lazydev.nvim', function()
  local lazydev = require 'lazydev'
  lazydev.setup {
    library = {
      -- Load luvit types when the `vim.uv` word is found
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      -- Load snacks types when Snacks is found
      { path = 'snacks.nvim', words = { 'Snacks' } },
    },
    -- Only enable in Neovim config / vim.pack plugin directories
    enabled = function(root_dir)
      local nvim_config = vim.fn.stdpath 'config'
      local nvim_data = vim.fn.stdpath 'data'

      if vim.startswith(root_dir, nvim_config) then
        return true
      end

      if vim.startswith(root_dir, nvim_data .. '/site/pack') then
        return true
      end

      if vim.uv.fs_stat(root_dir .. '/.luarc.json') or vim.uv.fs_stat(root_dir .. '/.luarc.jsonc') then
        return true
      end

      return false
    end,
  }
end)

lazyload.on_ft('lua', load)
lazyload.on_cmd('LazyDev', load)

package.preload['lazydev.integrations.blink'] = function()
  load()
  package.preload['lazydev.integrations.blink'] = nil
  package.loaded['lazydev.integrations.blink'] = nil
  return require 'lazydev.integrations.blink'
end
