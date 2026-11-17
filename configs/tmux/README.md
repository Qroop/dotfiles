# tmux

tmux keeps sessions alive and switches between projects. Windows, tabs and
terminals live in Neovim (see `configs/nvim`); tmux windows and panes are only
for things that do not work there.

- `tmux.conf`: the config, linked to `~/.config/tmux`.
- `tmux-clipboard.sh`: pipes stdin to `pbcopy`, `wl-copy` or `xclip`, whichever
  applies. Copy mode uses it.
- `CLAUDE.md`: rules for Claude Code when working on tmux config.

## Keys

The prefix is `<C-f>` (`<C-f><C-f>` sends a literal `<C-f>`). `<C-b>` is unbound.

| Key | Action |
| --- | --- |
| `<C-a>` (no prefix) | Open the sessionizer |
| `\|` / `-` | Split right / below in the current directory |
| `h` `j` `k` `l` | Select pane left / down / up / right |
| `n` | New window |
| `r` / `R` | Rename window / session |
| `X` | Kill session (asks first) |
| `v` | Copy mode |

In copy mode (vi keys): `v` selects, `V` selects lines, `<C-v>` toggles
rectangle, `y` copies to the system clipboard and exits, `<Esc>` cancels.

`:reload` re-sources the config. The mouse is on, windows and panes are
numbered from 1, and `escape-time` is 0.

## Status bar

At the top. The session name is on the left, the clock on the right. The window
list is hidden while a session has a single window. Colours follow the
lackluster-mint theme in Neovim.

## Sessionizer

`scripts/tmux-sessionizer` (adapted from ThePrimeagen's) is bound to `<C-a>`
inside tmux and in bash/zsh outside it. It opens an fzf list of:

- running sessions, shown as `[TMUX] name`, except the current one,
- the directories in `TS_DIRECT_PATHS`,
- the sub-directories of each entry in `TS_SEARCH_PATHS` (`path:depth`).

The list is configured in `configs/tmux-sessionizer/tmux-sessionizer.conf`.
Choosing an entry switches to its session, creating it first if needed. The
session is named after the directory's base name, with dots replaced by
underscores.

A new session is detached and then set up by sourcing `.tmux-sessionizer` from
the project directory, or `~/.tmux-sessionizer` if the project has none. The
global one (`configs/tmux-sessionizer/defaults`) starts `nvim .` in window 1.

The script also supports `-s`/`--vsplit`/`--hsplit` session commands
(`TS_SESSION_COMMANDS`); they are not used here.
