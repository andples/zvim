# zvim

Vim keybindings for the zsh command line.

- Starts in insert mode, with the usual shell shortcuts such as Ctrl-A, Ctrl-E and Option-Backspace
- Normal mode with text objects and surround, as in vim
- Yanks are copied to the system clipboard
- Typing is as fast as in plain zsh

## Install

Clone the repo and source `zvim.zsh` in your `.zshrc`, before any of your own `bindkey` lines.

```zsh
git clone https://github.com/andples/zvim ~/.zvim
```

```zsh
source ~/.zvim/zvim.zsh
```

## Keys

Insert mode:

| Key | Action |
|---|---|
| Option-Backspace / Option-d | Delete word back / forward |
| Option-b / Option-f | Word back / forward |
| Ctrl-A / Ctrl-E | Start / end of line |
| Ctrl-W / Ctrl-U / Ctrl-K | Delete word back / to start / to end |
| Ctrl-Y / Ctrl-_ | Paste deleted text / undo |
| Option-. | Last argument of the previous command |
| Ctrl-X Ctrl-E | Edit the line in `$EDITOR` (normal mode too) |
| Esc | Normal mode |

Normal mode, on top of zsh's vi mode:

| Key | Action |
|---|---|
| `ci"` `da(` `yi[` ... | Text objects for quotes and brackets |
| `cs"'` `ds"` `ys<motion>"` | Surround |
| `S"` in visual | Surround the selection |
| `y` `yy` `Y` | Yank, also to the clipboard |
| `i` `a` `I` `A` | Insert mode |

## Options

Set these in `.zshrc` before sourcing zvim.

| Variable | Default | Use |
|---|---|---|
| `ZVIM_NORMAL_KEYTIMEOUT` | `40` | Wait for the second key of `cs`/`ds`/`ys`, in 1/100 s |
| `ZVIM_CLIPBOARD_CMD` | `pbcopy`, `wl-copy`, `xclip` or `xsel` | Command yanks are piped to; empty to turn off |
| `ZVIM_PROMPT_REDRAW` | `0` | Redraw the prompt on mode switch, for prompts that show the mode |

## Tests

`./test.sh` runs the tests. It needs tmux.
