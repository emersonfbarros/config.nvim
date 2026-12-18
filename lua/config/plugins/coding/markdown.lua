local lazyload = require 'config.lazyload'
local pack = require 'config.pack'

pack.add({ pack.gh 'MeanderingProgrammer/render-markdown.nvim' }, { lazy = true })

local load = pack.loader('render-markdown.nvim', function()
  require('config.plugins.coding.treesitter').load()
  require('render-markdown').setup {
    heading = {
      sign = false,
      icons = { '󰎤 ', '󰎧 ', '󰎪 ', '󰎭 ', '󰎱 ', '󰎳 ' },
    },
    code = {
      sign = false,
    },
  }
end)

lazyload.on_ft('markdown', load)
lazyload.on_cmd('RenderMarkdown', load)
