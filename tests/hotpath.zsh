#!/usr/bin/env zsh -fi
# Every key in insert mode must go straight to a built-in zsh widget, so no shell code runs
# while typing. Fails, listing them, if any insert-mode key runs a shell function.
# Run: zsh -fi tests/hotpath.zsh
source ${0:A:h:h}/zvim.zsh >/dev/null

# Keys that run shell code on purpose, only when pressed (not while typing)
typeset -a allowed=('^X^E')
typeset -a slow
local line key widget
for line in ${(f)"$(bindkey -M viins)"}; do
  widget=${line##* }
  [[ $widget == undefined-key ]] && continue
  [[ $widgets[$widget] == builtin ]] && continue
  key=${(Q)${line% *}}
  (( ${allowed[(Ie)$key]} )) && continue
  # Widgets bound to a function, or to another widget by name (zle -N a b)
  slow+=("$line  ($widgets[$widget])")
done

if (( $#slow )); then
  print -u2 "FAIL: insert-mode keys that run shell code:"
  print -u2 -l -- "  "$^slow
  exit 1
fi
print "ok: all $(bindkey -M viins | grep -cv undefined-key) insert-mode bindings are built-in widgets (allowed: $allowed)"
