local pack = require 'config.pack'

-- Eager: installs the consolidated mini.nvim repository and mocks nvim-web-devicons
-- before any UI or plugin modules load.
pack.add { pack.gh 'nvim-mini/mini.nvim' }

local mini_icons = require 'mini.icons'
mini_icons.setup {}
mini_icons.mock_nvim_web_devicons()
