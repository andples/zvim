#!/usr/bin/env zsh -fi
# How long sourcing zvim takes, best of 20 fresh shells. The line editor is loaded first
# (bindkey -e): every interactive shell pays that ~3ms anyway, zvim or not.
# Run: zsh -fi bench/startup.zsh
local dir=${0:A:h:h} best=999 i t
for i in {1..20}; do
  t=$(zsh -fi -c "zmodload zsh/datetime; bindkey -e; s=\$EPOCHREALTIME; source $dir/zvim.zsh; print \$(( (EPOCHREALTIME - s) * 1000 ))" 2>/dev/null)
  (( t < best )) && best=$t
done
printf 'zvim startup: %.3f ms (best of 20)\n' $best
