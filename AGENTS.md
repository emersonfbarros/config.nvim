# Neovim Config AGENTS.md

## Repository Type
This is a **Neovim personal config** (Neovim 0.13+, native `vim.pack`) — not an application. No build/test commands apply. All code is Lua configuration loaded by Neovim at startup.

## Key Entry Points
- `init.lua` → enables `vim.loader` and requires `config`
- `lua/config/init.lua` → bootstraps `config.core` + `require('config.pack').setup()`
- `lua/config/pack.lua` → `vim.pack` helpers, `PackChanged` build/install hooks, explicit eager-vs-lazy policy table, and module loader
- `lua/config/lazyload.lua` → lazy-loading helpers (`on_vim_enter`, `on_override`, `on_very_lazy`, `on_event`, `on_ft`, `on_cmd`, `on_keys`)

## Code Organization (`lua/config/`)
| Directory | Purpose |
|-----------|---------|
| `core/` | Neovim options, keymaps, autocmds |
| `plugins/` | Self-contained plugin modules (`coding`, `editor`, `git`, `tools`, `ui`), each owning its `vim.pack.add()` spec, `setup()`, keymaps, and lazy trigger |
| `lsp/` | LSP servers and diagnostic/attach config |
| `keymaps/` | LSP buffer-local keymaps (`lsp.lua`) |
| `ui/` | Statusline (`heirline.lua`), visual configs |
| `utils/` | Shared utility functions |
| `ft/` | Filetype-specific settings (e.g., `go.lua`) |

## Formatting
- **stylua.toml** enforces 150 column width (unusual, intentionally wide)
- Quote style: `AutoPreferSingle`
- Call parentheses: `None`
- Sort requires: enabled

## Plugin Management & Requirements
- Plugins are managed natively by `vim.pack` and pinned in `nvim-pack-lock.json`.
- Update plugins with `:packupdate`; remove inactive plugins with `:packdel ++all`.
- `snacks.image` is enabled automatically when running under Kitty (`TERM`/`KITTY_PID`). Inline rendering of non-PNG/resized images requires ImageMagick (`magick`) on `PATH` (degrades gracefully without crashing when absent).

## Making Changes
1. Edit the relevant plugin or core module under `lua/config/`
2. Update `M.policy` in `lua/config/pack.lua` when adding, removing, or changing a plugin's load trigger
3. Reload Neovim to verify: `:luafile %` or `:restart`

## Reference
- Agent workflows and skills: `.agent/` (skills, workflows, agents)
- Plugin lockfile: `nvim-pack-lock.json`
- Legacy agent instructions: `.agent/AGENTS.md` (superseded by this file)
