#!/usr/bin/env bash
# Type-checks the mod's scripts against the game's own compiled scripts, without running the game.
#
#   tools/lint.sh <final.redscripts> <Codeware Scripts dir> [redscript-cli]
#
# <final.redscripts> is the game's r6/cache/final.redscripts (never commit it: it is CD PROJEKT RED's).
# <Codeware Scripts dir> is red4ext/plugins/Codeware/Scripts from the installed Codeware.
# redscript-cli is built from https://github.com/jac3km4/redscript (cargo build --release -p redscript-cli).
#
# Codeware's own sources report about 25 errors under lint (its native types come from its DLL at run time).
# Those are expected; the script fails only if an error points into mod/.
set -euo pipefail
bundle=$1; codeware=$2; cli=${3:-redscript-cli}
here=$(cd "$(dirname "$0")/.." && pwd)
out=$("$cli" lint -s "$codeware" -s "$here/mod/r6/scripts" -b "$bundle" --runtime-compatible 2>&1 | sed 's/\x1b\[[0-9;]*m//g' || true)
ours=$(printf '%s\n' "$out" | grep -A3 -E '^(error|warning)' | grep -B1 -A2 "$here/mod/" || true)
if [ -n "$ours" ]; then
  printf '%s\n' "$ours"
  echo "lint: errors in mod/"
  exit 1
fi
echo "lint: mod/ is clean"
