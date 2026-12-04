#!/usr/bin/env bash
# Type-checks the mod's scripts against the game's own compiled scripts, without running the game.
#
#   tools/lint.sh <final.redscripts> <Codeware Scripts dir> [redscript-cli]
#
# <final.redscripts> is the game's r6/cache/final.redscripts (never commit it: it is CD PROJEKT RED's).
# <Codeware Scripts dir> is red4ext/plugins/Codeware/Scripts from the installed Codeware.
# redscript-cli is built from https://github.com/jac3km4/redscript at tag v0.5.32, the version the game runs
# (git clone --branch v0.5.32 ...; cargo build --release -p redscript-cli). With 0.5.32, Codeware 1.21.6 and mod/
# lint clean. (redscript 1.0.x reports ~25 errors in Codeware's own sources, one of them fatal in game.)
# The script fails only if an error or warning points into mod/.
set -euo pipefail
bundle=$1; codeware=$2; cli=${3:-redscript-cli}
here=$(cd "$(dirname "$0")/.." && pwd)
out=$("$cli" lint -s "$codeware" -s "$here/mod/r6/scripts" -b "$bundle" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' || true)
ours=$(printf '%s\n' "$out" | grep -A3 -E '^(error|warning|ERROR|WARN)' | grep -B1 -A2 "$here/mod/" || true)
if [ -n "$ours" ]; then
  printf '%s\n' "$ours"
  echo "lint: errors in mod/"
  exit 1
fi
echo "lint: mod/ is clean"
