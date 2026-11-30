# zvim

Vim keys for the zsh command line, with no lag.

Insert mode is where you live. Every line starts there and the usual editing keys work in
it. Esc gives a sticky normal mode for the occasional bigger edit.

```zsh
source ~/code/zvim/zvim.zsh   # in .zshrc, before your own bindkey lines
```

## Why it's fast

zvim is built on zsh's own vi mode and the widgets zsh ships, which are compiled C.

- **No shell code runs while you type in insert mode.** Every insert-mode key is bound
  straight to a built-in widget. `tests/hotpath.zsh` fails if that ever changes. (Rust or
  any other external program would be slower: starting a process per key costs 1-3 ms.)
- **Esc doesn't wait.** `KEYTIMEOUT` is 10 ms in insert mode, only so Option keys and
  arrows (sent as Esc + key in one burst) still work. Normal mode waits longer for the
  2nd key of `cs`/`ds`/`ys`, which is never felt: `c`, `d` and `y` do nothing until
  their motion arrives anyway.
- **Switching modes doesn't redraw the prompt.** Redrawing reruns the prompt command
  (20-40 ms for starship in a git repo). The cursor shape shows the mode instead: a bar
  in insert mode, a block in normal mode.
- **Startup costs ~0.3 ms** (`bench/startup.zsh`).

## Keys

| Insert mode | |
|---|---|
| Option-Backspace / Option-d | delete word back / forward |
| Option-b / Option-f | word back / forward |
| Ctrl-A / Ctrl-E | start / end of line |
| Ctrl-W / Ctrl-U / Ctrl-K | delete word back / to start / to end |
| Ctrl-Y, Ctrl-_ | paste deleted text, undo |
| Option-. | last argument of the previous command |
| Backspace | deletes past where insert mode started (plain vi mode stops there) |
| Ctrl-X Ctrl-E | open the line in `$EDITOR` (also in normal mode) |
| Esc | normal mode |

Normal mode is zsh's vi mode (`w b e`, `dw`, `cw`, `x`, `u`, `.`, `v` for visual, ...),
plus:

| | |
|---|---|
| `ci"` `da(` `yi[` ... | text objects for quotes and brackets |
| `cs"'` `ds"` `ys<motion>"`, `S"` in visual | surround |
| `y` `yy` `Y`, `y` in visual | also copy to the system clipboard |
| `i` `a` `I` `A` | back to insert |

## Options

Set them before sourcing.

- `ZVIM_NORMAL_KEYTIMEOUT` (default 40): how long normal mode waits for the 2nd key of
  `cs`/`ds`/`ys`, in 1/100 s.
- `ZVIM_CLIPBOARD_CMD`: what yanks are piped to. Found at the first yank: `pbcopy`,
  `wl-copy`, `xclip` or `xsel`. Set it empty to keep yanks inside zsh. Deletes (`d`, `x`,
  `c`) never touch the clipboard, as in vim.
- `ZVIM_PROMPT_REDRAW=1`: redraw the prompt on mode switches, for a prompt that shows
  the mode (starship's `vimcmd_symbol`). Off by default because it's slow.

## Order in .zshrc

Source zvim **before** your own `bindkey` lines. It switches to vi mode, and bindings made
before that go to the emacs keymap, which is then unused. Prompt tools sourced after it
(starship) are fine: zvim takes back the mode-switch hook at the first prompt.

## Tests

```sh
./test.sh   # all of the below
zsh -fi tests/hotpath.zsh   # insert mode runs no shell code
tests/keys.sh               # types into a real zsh in a private tmux server
zsh -fi bench/startup.zsh   # startup time
```
