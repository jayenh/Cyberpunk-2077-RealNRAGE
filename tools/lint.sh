#!/usr/bin/env bash
# Type-checks the mod's scripts against the game's own compiled scripts, without running the game.
#
#   tools/lint.sh <final.redscripts> <Codeware Scripts dir> [redscript-cli]
#
# <final.redscripts> is the game's r6/cache/final.redscripts (never commit it: it is CD PROJEKT RED's).
# <Codeware Scripts dir> is red4ext/plugins/Codeware/Scripts from the installed Codeware.
# redscript-cli is built from https://github.com/jac3km4/redscript at tag v0.5.32, the version the game runs
# (git clone --branch v0.5.32 ...; cargo build --release -p redscript-cli). With 0.5.32, Codeware 1.22.1 and mod/
# lint clean (pass TweakXL's and ArchiveXL's Scripts dirs too, or GetRecords shows as unresolved). (redscript 1.0.x reports ~25 errors in Codeware's own sources, one of them fatal in game.)
# The script fails only if an error or warning points into mod/.
set -euo pipefail
bundle=$1; codeware=$2; cli=${3:-redscript-cli}
here=$(cd "$(dirname "$0")/.." && pwd)
out=$("$cli" lint -s "$codeware" -s "$here/mod/r6/scripts" -b "$bundle" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' || true)
ours=$(printf '%s\n' "$out" | grep -A3 -E '^(error|warning|ERROR|WARN)' | grep -B1 -A2 "$here/mod/" || true)
# Data check: every nemesis faction needs chrome records, titles and names (play test 2026-12-04: new factions
# came up empty because the chrome generator skipped them).
rules="$here/mod/r6/scripts/RealNRAGE/Core"
factions=$(sed -n '/func NemesisFactions/,/}/p' "$rules/Rules.reds" | grep -o 'n"[A-Za-z0-9]*"' | sed 's/n"//; s/"//' || true)
for f in $factions; do
  grep -q "n\"$f\")" "$rules/Chrome.reds" || ours="$ours
data: no chrome records for $f in Core/Chrome.reds (run tools/gen/genchrome.py)"
  grep -q "n\"$f\"" "$rules/Names.reds" || ours="$ours
data: no names for $f in Core/Names.reds"
done
if [ -n "$ours" ]; then
  printf '%s\n' "$ours"
  echo "lint: errors in mod/"
  exit 1
fi
echo "lint: mod/ is clean"
