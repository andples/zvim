# zvim: vim keys for the zsh command line, with no lag.
#
# Insert mode is where you live: every line starts there, and the usual editing keys work
# in it (Option-Backspace, Option-b/f, Ctrl-A/E/W/U/K). Esc gives a sticky normal mode for
# the occasional bigger edit; i/a/A/I go back.
#
# Speed rules:
#  - While you type in insert mode, no shell code from zvim runs: every key is bound
#    straight to one of zsh's built-in (C) widgets. tests/hotpath.zsh checks this.
#  - zvim's own code runs only on a mode switch (set the cursor shape and key timeout, a
#    few microseconds) and once at startup (well under a millisecond, bench/startup.zsh).
#  - The prompt isn't redrawn on a mode switch (that reruns the prompt command, e.g. 20-40ms
#    of starship). The cursor shape shows the mode instead: bar = insert, block = normal.
#
# Options (set before sourcing):
#   ZVIM_NORMAL_KEYTIMEOUT  how long normal mode waits for the 2nd key of cs/ds/ys, in
#                           1/100 s (default 40). Costs nothing while you type: the wait
#                           only happens if you stop after c, d or y.
#   ZVIM_PROMPT_REDRAW=1    redraw the prompt on mode switches (for a prompt that shows the
#                           mode, like starship's vimcmd_symbol). Off by default: it's slow.
#   ZVIM_CLIPBOARD_CMD      what normal-mode yanks (y, yy, Y, y in visual) are piped to, so
#                           they reach the system clipboard. Default: pbcopy, wl-copy, xclip
#                           or xsel, whichever exists. Set it empty to keep yanks in zsh.

[[ -o interactive ]] || return 0
(( ${+_zvim_loaded} )) && return 0
typeset -g _zvim_loaded=1

typeset -g ZVIM_NORMAL_KEYTIMEOUT=${ZVIM_NORMAL_KEYTIMEOUT:-40}
typeset -g ZVIM_PROMPT_REDRAW=${ZVIM_PROMPT_REDRAW:-0}

bindkey -v
# Insert mode: Esc must not wait. 1 = 10ms, only so Option-keys and arrows (which arrive
# as Esc + key in one burst) still work.
KEYTIMEOUT=1

() {
  local key widget km c

  # --- Insert mode: the usual editing keys, all built-in widgets ---
  local -a insert=(
    '^?'   backward-delete-char   # Backspace past where insert mode started (vi's stops)
    '^H'   backward-delete-char
    '^W'   backward-kill-word
    '^U'   backward-kill-line
    '^K'   kill-line
    '^A'   beginning-of-line
    '^E'   end-of-line
    '^Y'   yank
    '^_'   undo
    '^P'   up-line-or-history
    '^N'   down-line-or-history
    '^[^?' backward-kill-word     # Option-Backspace
    '^[d'  kill-word              # Option-d
    '^[b'  backward-word          # Option-b
    '^[f'  forward-word           # Option-f
    '^[.'  insert-last-word       # Option-.
  )
  for key widget in $insert; do bindkey -M viins -- $key $widget; done

  # --- Normal mode extras (zsh ships these; they autoload on first use) ---
  # Text objects: ci" da( yi[ ...
  autoload -Uz select-quoted select-bracketed surround edit-command-line
  zle -N select-quoted
  zle -N select-bracketed
  for km in viopp visual; do
    for c in {a,i}{\',\",\`}; do bindkey -M $km -- $c select-quoted; done
    for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do bindkey -M $km -- $c select-bracketed; done
  done

  # Surround: cs"' changes "" to '', ds" deletes them, ys<motion>" adds them, S in visual
  zle -N delete-surround surround
  zle -N add-surround surround
  zle -N change-surround surround
  bindkey -M vicmd cs change-surround
  bindkey -M vicmd ds delete-surround
  bindkey -M vicmd ys add-surround
  bindkey -M visual S add-surround

  # Yanks also go to the system clipboard. Only these widgets are wrapped (normal and visual
  # mode); insert mode is untouched. Deletes (d, x, c) stay in zsh, as vim's do.
  if [[ ${ZVIM_CLIPBOARD_CMD-auto} != '' ]]; then
    for widget in vi-yank vi-yank-whole-line vi-yank-eol; do zle -N $widget _zvim_yank; done
  fi

  # Ctrl-X Ctrl-E opens the line in $EDITOR, in either mode
  zle -N edit-command-line
  bindkey -M viins '^X^E' edit-command-line
  bindkey -M vicmd '^X^E' edit-command-line
}

# Run zsh's own yank, then hand the yanked text to the clipboard command in the background,
# so a slow clipboard never holds up the line.
_zvim_yank() {
  zle .$WIDGET -- "$@" || return
  # Found at the first yank, not at startup: looking up a command makes zsh scan all of
  # $PATH (~3ms)
  if (( ! ${+ZVIM_CLIPBOARD_CMD} )); then
    if (( $+commands[pbcopy] )); then ZVIM_CLIPBOARD_CMD=pbcopy
    elif [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then ZVIM_CLIPBOARD_CMD=wl-copy
    elif [[ -n $DISPLAY ]] && (( $+commands[xclip] )); then ZVIM_CLIPBOARD_CMD='xclip -selection clipboard'
    elif [[ -n $DISPLAY ]] && (( $+commands[xsel] )); then ZVIM_CLIPBOARD_CMD='xsel --clipboard --input'
    else typeset -g ZVIM_CLIPBOARD_CMD=
    fi
  fi
  [[ -n $CUTBUFFER && -n $ZVIM_CLIPBOARD_CMD ]] && { print -rn -- $CUTBUFFER | eval $ZVIM_CLIPBOARD_CMD } &!
  return 0
}

# --- Mode switches: cursor shape and key timeout ---
# Normal mode can wait longer for a 2nd key (cs, ds, ys) without anyone noticing: c, d and
# y do nothing until their motion arrives anyway.
_zvim_keymap_select() {
  if [[ $KEYMAP == vicmd ]]; then
    KEYTIMEOUT=$ZVIM_NORMAL_KEYTIMEOUT
    print -n '\e[2 q'   # block
  else
    KEYTIMEOUT=1
    print -n '\e[6 q'   # bar
  fi
  (( ZVIM_PROMPT_REDRAW )) && zle reset-prompt
  return 0
}
_zvim_line_init() {
  KEYTIMEOUT=1
  print -n '\e[6 q'
}
zle -N zle-keymap-select _zvim_keymap_select
zle -N zle-line-init _zvim_line_init

# Programs started from the shell get the terminal's own cursor back.
# (Hooks are added to the arrays directly: autoloading add-zsh-hook costs ~0.2ms.)
_zvim_preexec() { print -n '\e[0 q' }
typeset -ga preexec_functions precmd_functions
preexec_functions+=(_zvim_preexec)

# Prompt tools loaded after zvim (starship) install their own zle-keymap-select, which
# redraws the prompt on every mode switch. Take it back once, at the first prompt.
_zvim_claim() {
  zle -N zle-keymap-select _zvim_keymap_select
  precmd_functions=(${precmd_functions:#_zvim_claim})
  unfunction _zvim_claim
}
precmd_functions+=(_zvim_claim)
