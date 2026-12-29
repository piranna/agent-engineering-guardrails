#!/bin/sh
# Repository consistency checks (run in CI):
#  1. skills/*/references/ are identical to rules/
#  2. rule IDs in rules/ and dist/AGENTS.baseline.md match, with no duplicates
#  3. a single version string is used everywhere
set -u
root=$(cd "$(dirname "$0")/.." && pwd); cd "$root" || exit 1
fail=0
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

"$root/scripts/sync-skill.sh" --check || fail=1

grep -hoE '^## EAG-[A-Z]+-[0-9]+' rules/*.md | cut -c4- | sort > "$tmp/rules"
grep -oE '^- EAG-[A-Z]+-[0-9]+' dist/AGENTS.baseline.md | cut -c3- | sort > "$tmp/dist"
if ! diff "$tmp/rules" "$tmp/dist" > "$tmp/d"; then
  echo "rule IDs differ between rules/ (<) and dist/AGENTS.baseline.md (>):" >&2; cat "$tmp/d" >&2; fail=1
fi
dups=$(uniq -d "$tmp/rules"); [ -z "$dups" ] || { echo "duplicate rule IDs: $dups" >&2; fail=1; }

{ grep -hoiE 'draft [0-9]+(\.[0-9]+)*' README.md SPEC.md dist/AGENTS.baseline.md rules/*.md
  grep -ho 'version: "[0-9.]*"' skills/*/SKILL.md | sed 's/version: "\(.*\)"/draft \1/'; } | tr A-Z a-z | sort -u > "$tmp/v"
if [ "$(wc -l < "$tmp/v")" -ne 1 ]; then echo "inconsistent versions:" >&2; cat "$tmp/v" >&2; fail=1; fi

[ $fail -eq 0 ] && echo "ok"
exit $fail
