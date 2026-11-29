#!/usr/bin/env bash
# Types into a real interactive zsh (in a private tmux server) and checks what ran.
# Run: tests/keys.sh   (needs tmux)
set -u
DIR=$(cd "$(dirname "$0")/.." && pwd)
SOCK=zvimtest-$$
HOMEDIR=$(mktemp -d)
cat > "$HOMEDIR/.zshrc" <<EOF
PS1='> '
source "$DIR/zvim.zsh"
EOF
pass=0 fail=0

tm() { tmux -L "$SOCK" "$@"; }
start() {
  tm kill-server 2>/dev/null
  tm new -d -s t -x 100 -y 20 "ZDOTDIR=$HOMEDIR zsh -i"
  sleep 0.6
}
keys() { tm send-keys -t t "$@"; sleep 0.15; }
esc() { keys Escape; }   # its own call, so it isn't read as Option-<next key>
# check NAME EXPECTED: the last output line must equal EXPECTED
check() {
  sleep 0.3
  got=$(tm capture-pane -p -t t | sed '/^$/d' | grep -v '^>' | tail -1)
  if [ "$got" = "$2" ]; then pass=$((pass+1)); echo "ok   $1"
  else fail=$((fail+1)); echo "FAIL $1: expected [$2], got [$got]"; fi
  tm send-keys -t t C-c; sleep 0.1; tm send-keys -t t 'clear' Enter; sleep 0.2
}

start
keys 'echo typed' Enter;                                   check "starts in insert mode" "typed"
keys 'echo one two'; keys M-BSpace; keys 'X' Enter;         check "Option-Backspace deletes a word" "one X"
keys 'echo one two'; keys M-b; keys 'X' Enter;              check "Option-b jumps back a word" "one Xtwo"
keys 'echo abc'; esc; keys i; keys BSpace BSpace Enter;     check "Backspace goes past the insert point" "c"
keys 'echo one two three'; esc; keys b d w Enter;           check "Esc b dw" "one two"
keys 'echo abcd'; esc; keys x; keys x; keys Enter;          check "normal mode is sticky" "ab"
esc; keys Enter; keys 'echo fresh' Enter;                   check "next line starts in insert after Enter in normal" "fresh"
keys 'echo "a b"'; esc; keys c i '"'; keys z Enter;         check 'ci" (text object)' "z"
keys 'echo "a b"'; esc; keys h c s '"' "'"; keys Enter;      check "cs\"' (surround)" "a b"
keys 'echo (x)'; esc; keys d s ')'; keys Enter;              check "ds) (surround)" "x"
keys 'echo hi'; keys C-a; keys 'X'; keys C-e; keys 'Y' Enter; check "Ctrl-A / Ctrl-E" "zsh: command not found: Xecho"

tm kill-server 2>/dev/null; rm -rf "$HOMEDIR"
echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
