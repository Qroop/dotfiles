# Neovim configuration
Multi-file, minimal, Neovim configuration.

## LSP

All language tooling is managed by [mason.nvim](https://github.com/mason-org/mason.nvim)
from inside Neovim, so nothing has to be installed through pacman/brew/`dotnet
tool` by hand. `lua/lsp/servers/` contains server configuration,
`lua/lsp/formatting.lua` configures tools and formatters, and
`lua/lsp/diagnostics.lua` configures diagnostics.

| Plugin | Role |
| --- | --- |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | Downloads servers/tools and puts them on `$PATH` |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | Installs `ensure_installed` servers and enables every installed one |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Base config (`cmd`, `filetypes`, root markers) per server |
| [mason-tool-installer.nvim](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) | Non-LSP tools (formatters) |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Runs the formatters |

Installed servers: `lua_ls`, `gopls`.
Installed tools: every formatter in `formatters_by_ft` (`stylua`, `goimports`,
`gofumpt`, `clang-format`, `jq`).

Per-server overrides live in `lua/lsp/servers/<server>.lua` and are merged on
top of nvim-lspconfig's defaults. `lua_ls` enables codelens and inlay hints,
and `gopls` enables semantic tokens. C# has no language server; it is only
formatted.

### Adding a language

1. Add the server name to `servers` in `lua/lsp/servers/init.lua`.
2. Create `lua/lsp/servers/<server>.lua` returning a table of overrides.
3. Optionally add a formatter to `formatters_by_ft` in
   `lua/lsp/formatting.lua`; Mason installs it automatically.

Restart Neovim and Mason installs whatever is missing.

### Commands

| Command | Action |
| --- | --- |
| `:Mason` | Installer UI — see what is installed, install/update/remove |
| `:MasonToolsUpdate` | Update the tools from `mason-tool-installer` |
| `:ConformInfo` | Which formatters apply to the current buffer |
| `:checkhealth mason` | Check Mason's own prerequisites |

Mason only downloads the servers; the runtimes they need must exist on the
system (a Go toolchain for `gopls`).

## Building

`<C-c>` (`lua/compile.lua`) prompts with `Compilation command:`, prefilled with
the last command used this session (initially `make -k`). It saves all buffers,
runs the command asynchronously and streams the output into a `*compilation*`
split at the bottom (focus stays in your code). `<CR>` on a `file:line` line
jumps to it, `q` closes the window. When the command finishes the output is also
loaded into the quickfix list.
Quickfix bindings live under `<leader>q` (`lua/keymaps/quickfix.lua`):

| Key | Action |
| --- | --- |
| `<leader>qq` | Toggle the quickfix window |
| `<leader>qn` / `<leader>qp` | Next / previous entry (wraps around) |
| `<leader>qf` / `<leader>ql` | First / last entry |
| `<leader>qo` / `<leader>qO` | Older / newer quickfix list |

## Pickers

`mini.pick` and `mini.extra` provide the picker interface. Their configuration
lives in `lua/plugins/mini.lua`; all general pickers are grouped under
`<leader>f`.

| Key | Action |
| --- | --- |
| `<leader>ff` / `<leader><leader>` | Files |
| `<leader>fb` / `<leader>fo` | Open buffers / recently opened files |
| `<leader>fg` / `<leader>fF` / `<leader>fr` | Live grep / live grep in filtered files / resume the previous picker |
| `<leader>fh` / `<leader>fk` / `<leader>fC` | Help tags / keymaps / Ex commands |
| `<leader>fc` / `<leader>fp` / `<leader>fv` | Workspace classes and types / procedures / variables |
| `<leader>fd` / `<leader>fl` / `<leader>fm` | Diagnostics / lines in the current buffer / marks |
| `<leader>fs` / `<leader>fM` | Spelling suggestions / man pages |
| `<leader>fB` / `<leader>fD` / `<leader>fG` | Git branches / changed files / commits |
| `<leader>fH` / `<leader>fO` / `<leader>fR` | Command history / options / registers |

The class/type, procedure, and variable pickers are backed by
`workspace/symbol`, so their coverage depends on the attached language server.
`go` and `gO` continue to list symbols in the current file and across the
workspace without filtering.

## Formatting

`gf` formats the buffer (or selection in visual mode) through conform:
`stylua` for Lua, `goimports` + `gofumpt` for Go, `clang-format` for C# and
`jq --tab` for JSON. Filetypes without a
configured formatter fall back to the language server's own formatter, so `gf`
keeps working everywhere.

## Completion

Completion is handled by [blink.cmp](https://github.com/Saghen/blink.cmp)
(configured in `lua/completion.lua`), which merges these sources into a single
menu:

- **LSP** — from the servers enabled in `lua/lsp/servers/init.lua`
- **Snippets** — Neovim's built-in `vim.snippet` engine with the
  [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) collection
- **Path** and **buffer** words

There is deliberately no LLM-based completion in this config.

### Keys

| Key | Action |
| --- | --- |
| _(automatic)_ | The menu opens as you type |
| `<C-j>` / `<C-k>` | Select next / previous item |
| `<CR>` | Accept the selected item (plain newline if nothing is selected) |
| `<Tab>` | Jump to next snippet placeholder, otherwise tab out of a closing pair (`)`, `]`, `}`, `"`, `'`), otherwise insert a tab |
| `<S-Tab>` | Jump to previous snippet placeholder |
| `<C-space>` | Open menu / toggle documentation |
| `<C-e>` | Hide the menu |
| `<C-b>` / `<C-f>` | Scroll the documentation window |

### Setup

- blink.cmp is pinned to the `1.*` release range so `vim.pack` checks out a tag,
  which lets blink download its prebuilt Rust fuzzy matcher. If the download
  fails it falls back to the Lua matcher with a warning; `:checkhealth blink`
  shows which one is in use.

## Tabout

[neotab.nvim](https://github.com/kawre/neotab.nvim) moves the cursor past a
closing quote/bracket when `<Tab>` is pressed next to one. It is configured in
`lua/completion.lua` with an empty `tabkey`, so `<Tab>` stays owned by
blink.cmp, which calls `require('neotab').tabout()` after trying a snippet
jump. `mini.pairs` still inserts the closing character; neotab only jumps over
it.

## Git signs

[mini.diff](https://github.com/nvim-mini/mini.diff) shows added/changed/deleted
lines against the git index in the sign column. In oil,
[oil-git-status.nvim](https://github.com/refractalize/oil-git-status.nvim)
shows each file's git status (index and working tree) in a two-character sign
column. Both are set up in `lua/plugins/`.

## Markdown

Markdown rendering is handled by
[render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)
(configured in `lua/plugins/ui.lua`).

- It is enabled for Markdown buffers only.
- It uses the plugin's default modal behavior, so rendered Markdown shows in
  normal mode and the raw text is shown while editing in insert mode.
