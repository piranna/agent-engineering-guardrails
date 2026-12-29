#!/bin/sh
# Keep skills/engineering-agent-guardrails/references/ identical to rules/.
#   scripts/sync-skill.sh          copy rules/*.md into the skill
#   scripts/sync-skill.sh --check  exit 1 if they differ (for CI / pre-commit)
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
dest="$root/skills/engineering-agent-guardrails/references"
mkdir -p "$dest"
status=0
for src in "$root"/rules/*.md; do
  name=$(basename "$src")
  if [ "${1:-}" = "--check" ]; then
    cmp -s "$src" "$dest/$name" || { echo "out of date: references/$name" >&2; status=1; }
  else
    cp "$src" "$dest/$name"
  fi
done
for copy in "$dest"/*.md; do
  [ -e "$root/rules/$(basename "$copy")" ] || { echo "stale file: $copy" >&2; status=1; }
done
exit $status
