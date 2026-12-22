#!/usr/bin/env bash
# List docs whose described code changed since the doc was last checked.
#
# A doc opts in with two lines near the top:
#   > Checked against: git:9c4e1d2 (2026-12-21)
#   > Describes: src/orders/service.ts, src/orders/export.ts
#
# Run from anywhere inside the repository. Prints one line per stale doc,
# with the files that changed, and exits 1 if any doc is stale or its
# commit can't be found; exits 0 when every doc is current.
set -uo pipefail

cd "$(git rev-parse --show-toplevel)" || exit 2

status=0
checked=0

while IFS= read -r doc; do
  commit=$(sed -n 's/^> Checked against: git:\([0-9a-fA-F]\{4,40\}\).*/\1/p' "$doc" | head -n 1)
  describes=$(sed -n 's/^> Describes: //p' "$doc" | head -n 1)
  [ -n "$commit" ] && [ -n "$describes" ] || continue
  checked=$((checked + 1))

  if ! git cat-file -e "${commit}^{commit}" 2>/dev/null; then
    echo "UNKNOWN  $doc  (commit $commit not in this repository)"
    status=1
    continue
  fi

  # Split the comma-separated list into paths, trimming spaces.
  paths=()
  IFS=',' read -r -a parts <<< "$describes"
  for part in "${parts[@]}"; do
    part="${part#"${part%%[![:space:]]*}"}"
    part="${part%"${part##*[![:space:]]}"}"
    [ -n "$part" ] && paths+=("$part")
  done
  if [ "${#paths[@]}" -eq 0 ]; then
    echo "EMPTY    $doc  (Describes lists no paths)"
    status=1
    continue
  fi

  # Committed changes since the check, plus uncommitted edits to those paths.
  changed=$(git diff --name-only "$commit" -- "${paths[@]}")
  if [ -n "$changed" ]; then
    echo "STALE    $doc  (changed since $commit: $(echo "$changed" | paste -sd ' ' -))"
    status=1
  fi
done < <(git ls-files '*.md' '*.mdx')

echo "Checked $checked doc(s) with a Describes line."
exit $status
