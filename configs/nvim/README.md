# Neovim

Multi-file, minimal config. Neovim is the workspace: tabpages are the
"windows" of a project, terminals are buffers inside those tabpages, and tmux
only keeps the process alive and switches between projects (see
`configs/tmux`).

`init.lua` sets the leader (`<Space>`) and loads, in order: `options`, `lsp`,
`colorscheme`, `plugins`, `completion`, `keymaps`, `autocommands`, `tabline`.
Plugins are managed by the built-in `vim.pack`; revisions are pinned in
`nvim-pack-lock.json`.

## Layout

| Path | Contents |
| --- | --- |
| `lua/options.lua` | Options: hard tabs (width 4), relative numbers, system clipboard, undo file, no swap file |
| `lua/colorscheme.lua` | lackluster-mint with a few highlight overrides (green comments, dark floats) matching the tmux status bar |
| `lua/plugins/` | `vim.pack.add` list plus one setup file per plugin |
| `lua/completion.lua` | blink.cmp and neotab |
| `lua/lsp/` | Mason, servers (`servers/`), formatting, diagnostics |
| `lua/keymaps/` | Keymaps grouped by topic |
| `lua/pickers.lua` | Custom mini.pick pickers (workspace symbols by kind, changed files, man pages) |
| `lua/tabline.lua` | Custom tabline |
| `lua/autocommands.lua` | Autocommands |

## Tabpages and terminals

Tabpages replace tmux windows. Each action has two bindings: `<C-t>{key}` (works
in normal and terminal mode) and `<leader>t{key}` (normal mode).

| Key | Action |
| --- | --- |
| `1`-`9` | Go to tabpage N (`<A-1>`-`<A-9>` also work in normal and terminal mode) |
| `n` / `N` | New tabpage / new tabpage before the current one |
| `t` | New tabpage with a terminal |
| `c` / `o` | Close tabpage / close all other tabpages |
| `l` / `h` | Next / previous tabpage |
| `L` / `H` | Move tabpage right / left |
| `r` | Rename tabpage |
| `<C-t>` / `<leader>` | Last accessed tabpage (`<C-t><C-t>`, `<leader>t<leader>`) |

The tabline shows `N: label`, with ` +` when any window in the tab has unsaved
changes. The label is the name set with `r`, otherwise `term` for a terminal,
`dir/` for oil, or the file name.

Terminals are regular `:terminal` buffers:

- Entering a terminal buffer starts insert mode.
- `<Esc><Esc>` leaves terminal mode.
- `<C-w>` in terminal mode leaves terminal mode and starts a window command.
- `<leader>|` and `<leader>-` split vertically and horizontally.

## Files and navigation

| Key | Action |
| --- | --- |
| `<leader>e` | Toggle [oil.nvim](https://github.com/stevearc/oil.nvim) |
| `s` / `S` | [flash.nvim](https://github.com/folke/flash.nvim) jump / treesitter jump |
| `r` (operator) / `R` (operator, visual) | Remote flash / treesitter search |
| `<C-s>` (command line) | Toggle flash in search |
| `gx` | URL under the cursor opens in the browser; a path opens in Neovim |
| `<leader>w` | Toggle wrap |

Inside oil: `<Tab>` previews, `<BS>` goes to the parent, `<C-h>` toggles hidden
files, `<C-r>` refreshes, `<Esc>` closes, `<leader>h` shows help. Simple edits
are applied without confirmation. Columns are permissions, size and mtime, and
[oil-git-status.nvim](https://github.com/refractalize/oil-git-status.nvim) adds
git status signs.

`<C-d>`, `<C-u>`, `n` and `N` recentre the cursor. `<Esc>` clears search
highlight. `Q` rewraps the line (visual: the selection) with `gq`.

## Pickers

[mini.pick](https://github.com/nvim-mini/mini.pick) and `mini.extra` open at the
bottom of the screen. In a picker, `<C-j>`/`<C-k>` move, `<C-s>`/`<C-v>`/`<C-t>`
open the choice in a split / vsplit / tabpage.

| Key | Action |
| --- | --- |
| `<leader>ff` / `<leader><leader>` | Files |
| `<leader>fb` / `<leader>fo` | Open buffers / recent files |
| `<leader>fg` / `<leader>fr` | Live grep / resume previous picker |
| `<leader>fl` / `<leader>fm` | Lines in the buffer / marks |
| `<leader>fh` / `<leader>fk` / `<leader>fC` | Help tags / keymaps / Ex commands |
| `<leader>fH` / `<leader>fO` / `<leader>fR` | Command history / options / registers |
| `<leader>fM` / `<leader>fs` | Man pages / spelling suggestions |
| `<leader>fd` | Diagnostics |
| `<leader>fc` / `<leader>fp` / `<leader>fv` | Workspace classes and types / procedures / variables |
| `<leader>fB` / `<leader>fD` / `<leader>fG` | Git branches / changed files / commits |

The class, procedure and variable pickers filter `workspace/symbol` results by
symbol kind, so they depend on the attached server.

## LSP, formatting and building

[mason.nvim](https://github.com/mason-org/mason.nvim) installs everything from
inside Neovim; the runtimes (a Go toolchain for `gopls`) must exist on the
system.

- Servers: `lua_ls` and `gopls`, listed in `lua/lsp/servers/init.lua`. A server
  can have overrides in `lua/lsp/servers/<name>.lua` (`gopls` enables semantic
  tokens, `lua_ls` enables code lenses and inlay hints).
- Formatters, in `lua/lsp/formatting.lua`: `stylua` (Lua), `goimports` +
  `gofumpt` (Go), `clang-format` (C#). conform.nvim runs them and falls back to
  the language server for other filetypes. Mason installs whatever is listed.
- Diagnostics are shown as virtual text.
- C# has no language server; it is only formatted and built.

To add a language: add the server to `lua/lsp/servers/init.lua`, add an
override file if needed, and add formatters to `formatters_by_ft`.

| Key | Action |
| --- | --- |
| `gd` / `gi` / `gr` | Definition / implementation / references (picker) |
| `go` / `gO` | Document / workspace symbols (picker) |
| `ga` / `gn` | Code action / rename |
| `gf` | Format buffer or selection |
| `<leader>d` / `<leader>q` | Line diagnostics float / diagnostics to location list |
| `<C-c>` | `:make` (`go build` in Go buffers, `dotnet build` in C# buffers) |
| `<leader>M` | `:Mason` |

The default `gr*` mappings are removed. `gt` is left to the built-in
next-tabpage.

## Completion

[blink.cmp](https://github.com/Saghen/blink.cmp), pinned to `1.*` so it can
fetch its prebuilt fuzzy matcher (`:checkhealth blink` shows which matcher is
used). Sources: LSP, path, snippets
([friendly-snippets](https://github.com/rafamadriz/friendly-snippets) through
`vim.snippet`) and buffer words. The menu and documentation open
automatically, nothing is preselected, and there is no LLM completion.

| Key | Action |
| --- | --- |
| `<C-j>` / `<C-k>` | Select next / previous item (snippets are only expanded on accept) |
| `<CR>` | Accept the selected item, otherwise a normal newline |
| `<Tab>` / `<S-Tab>` | Next / previous snippet placeholder; `<Tab>` otherwise jumps out of a closing `)`, `]`, `}`, `"`, `'` ([neotab.nvim](https://github.com/kawre/neotab.nvim)), otherwise inserts a tab |
| `<C-space>` | Open the menu / toggle documentation |
| `<C-e>` | Hide the menu |
| `<C-b>` / `<C-f>` | Scroll documentation (inside tmux, `<C-f>` is the tmux prefix) |

Command-line completion uses `<C-j>`/`<C-k>` and the arrow keys.

## Git, markdown and the rest

- `<leader>g` opens [Neogit](https://github.com/NeogitOrg/neogit) in the current
  window. Pickers use mini.pick, and `<C-t>` is unbound in its status buffer so
  the tabpage keys keep working.
- [mini.diff](https://github.com/nvim-mini/mini.diff) shows changes against the
  git index in the sign column.
- [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)
  renders Markdown buffers in normal mode and shows raw text while inserting.
  `<leader>m` toggles it.
- `mini.pairs` closes brackets and quotes, and `mini.notify` shows
  notifications (LSP progress is off).
- [which-key.nvim](https://github.com/folke/which-key.nvim) shows pending keys
  at the bottom of the screen. Groups: `<leader>f` Find, `<leader>s` Source,
  `<leader>t` Tabpage.

## Autocommands

- Yanked text is highlighted.
- `checktime` runs on focus, buffer enter and cursor hold, so files changed on
  disk (for example by Claude Code) reload.
- Unmodified `[No Name]` buffers are deleted when hidden.
- Terminals show line numbers and start in insert mode.
- `makeprg` is set per filetype (see above).

## Reloading

`<leader>s{key}` re-requires one module and `<leader>ss` all of them: `k`
keymaps, `o` options, `a` autocommands, `l` lsp, `c` colorscheme, `C`
completion, `p` plugins.

## Plugins

Update with `:lua vim.pack.update()`. The lockfile is tracked in git.
