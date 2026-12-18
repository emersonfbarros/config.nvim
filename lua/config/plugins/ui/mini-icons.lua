local pack = require 'config.pack'

-- Eager: installs the consolidated mini.nvim repository and mocks nvim-web-devicons
-- before any UI or plugin modules load.
pack.add { pack.gh 'nvim-mini/mini.nvim' }

-- Let filename/filetype rules win over generic extension icons (e.g. docker-compose.yml, buf.yaml, queries/*.scm)
local ext3_blocklist = { scm = true, txt = true, yml = true }
local ext4_blocklist = { json = true, yaml = true }

local mini_icons = require 'mini.icons'
mini_icons.setup {
  use_file_extension = function(ext, _)
    return not (ext3_blocklist[ext:sub(-3)] or ext4_blocklist[ext:sub(-4)])
  end,
}
mini_icons.mock_nvim_web_devicons()
