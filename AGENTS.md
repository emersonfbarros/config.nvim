# Neovim Config AGENTS.md

## Repository Type
This is a **Neovim personal config** — not an application. No build/test commands apply. All code is Lua configuration loaded by Neovim at startup.

## Key Entry Points
- `init.lua` → requires `config`
- `lua/config/init.lua` → bootstraps core + lazy.nvim plugin manager
- `lua/config/lazy.lua` → plugin definitions (imports from `config.plugins.*`)

## Code Organization (`lua/config/`)
| Directory | Purpose |
|-----------|---------|
| `core/` | Neovim options, keymaps, autocmds |
| `plugins/` | Plugin configs (coding, editor, git, tools, ui) |
| `lsp/` | LSP servers and config |
| `keymaps/` | Keybinding modules |
| `ui/` | Statusline (heirline), visual configs |
| `utils/` | Shared utility functions |
| `ft/` | Filetype-specific settings (e.g., `go.lua`) |

## Formatting
- **stylua.toml** enforces 150 column width (unusual, intentionally wide)
- Quote style: `AutoPreferSingle`
- Sort requires: enabled

## Making Changes
1. Edit the relevant plugin or core module under `lua/config/`
2. Reload Neovim to verify: `:luafile %` or restart

## Reference
- Agent workflows and skills: `.agent/` (skills, workflows, agents)
- Plugin list with commits: `lazy-lock.json`
- Legacy agent instructions: `.agent/AGENTS.md` (superseded by this file)