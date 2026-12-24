#!/usr/bin/env bash
set -u

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
cd -- "$root" || exit 2
shopt -s nullglob

fail=0
err() {
  printf 'check-catalog: %s\n' "$1" >&2
  fail=1
}

if [ ! -f README.md ]; then
  err "README.md: not found"
  exit 1
fi

links=$(grep -oE '\]\((agents/[^/)]+\.md|skills/[^/)]+/SKILL\.md)\)' README.md | sed -e 's/^](//' -e 's/)$//')

for path in agents/*.md skills/*/SKILL.md; do
  count=$(printf '%s\n' "$links" | grep -cxF -- "$path")
  if [ "$count" -eq 0 ]; then
    err "$path: no catalog link in README.md"
  elif [ "$count" -gt 1 ]; then
    err "$path: $count catalog links in README.md, expected 1"
  fi
done

while IFS= read -r link; do
  [ -n "$link" ] || continue
  [ -f "$link" ] || err "$link: linked from README.md but the file does not exist"
done <<EOF_LINKS
$(printf '%s\n' "$links" | sort -u)
EOF_LINKS

for agent in agents/*.md; do
  if ! sed -n -e '1{/^---[[:space:]]*$/!q;}' -e '2,${/^---[[:space:]]*$/q;p;}' "$agent" |
    grep -qE '^model:[[:space:]]*inherit[[:space:]]*$'; then
    err "$agent: frontmatter lacks model: inherit"
  fi
done

exit "$fail"
