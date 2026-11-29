#!/usr/bin/env bash
# Runs every check. Exit code is non-zero if any fails.
cd "$(dirname "$0")" || exit 1
status=0
zsh -n zvim.zsh || status=1
zsh -fi tests/hotpath.zsh 2>&1 | tr -d '\033'
[ "${PIPESTATUS[0]}" = 0 ] || status=1
tests/keys.sh || status=1
zsh -fi bench/startup.zsh 2>/dev/null | tr -d '\033'
exit $status
