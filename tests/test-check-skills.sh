#!/usr/bin/env bash
set -u

here=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null && pwd -P)
check=$here/check-skills.sh

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0
ok() { pass=$((pass + 1)); }
bad() { fail=$((fail + 1)); echo "FAIL: $1"; }

n=0
root=
new() {
  n=$((n + 1))
  root=$tmp/r$n
  mkdir -p "$root/skills"
}

skill() {
  mkdir -p "$root/skills/$1"
  printf -- '---\nname: %s\ndescription: %s\n---\n\n%s\n' "$2" "$3" "${4:-Body.}" >"$root/skills/$1/SKILL.md"
}

raw() {
  mkdir -p "$root/skills/$1"
  printf '%s\n' "$2" >"$root/skills/$1/SKILL.md"
}

run() { (cd "$root" && "$check" >"$tmp/out" 2>"$tmp/err"); }

passes() {
  if run; then ok; else bad "$1: expected success, got: $(cat "$tmp/err")"; fi
}

fails() {
  if run; then
    bad "$1: expected failure"
  elif ! grep -qF -- "$2" "$tmp/err"; then
    bad "$1: stderr lacks '$2': $(cat "$tmp/err")"
  else
    ok
  fi
}

repeat() {
  local s
  printf -v s '%*s' "$1" ''
  REPLY=${s// /$2}
}

with_link() {
  new
  skill demo demo "A description." "$1"
  mkdir -p "$root/skills/demo/references" "$root/skills/other"
  echo x >"$root/skills/demo/references/real.md"
  echo x >"$root/skills/other/SKILL.md.txt"
}

new; skill demo demo "A description."
passes "valid skill"

new; skill one one "First."; skill two two "Second."
passes "two valid skills"
if grep -q 'checked 2 skills' "$tmp/out"; then ok; else bad "two valid skills: count not reported"; fi

new
passes "empty skills directory"

new; rmdir "$root/skills"
fails "no skills directory" "repository root"

new; raw demo $'---\nname: demo\ndescription: Fine.\ncompatibility: Linux.\n---\nBody.'
passes "extra frontmatter key"

new; skill demo other "A description."
fails "name mismatch" "skills/demo/SKILL.md: name 'other' does not match directory 'demo'"

new; raw demo $'---\ndescription: Fine.\n---\nBody.'
fails "name missing" "skills/demo/SKILL.md: name is missing"

new; raw demo $'---\nname: demo  \t\ndescription: Fine.\n---\nBody.'
passes "name with trailing whitespace"

new; raw demo $'---\ndescription: Fine.\n---\nname: demo'
fails "name only in the body" "name is missing"

new; raw demo $'name: demo\ndescription: Fine.'
fails "no frontmatter" "no frontmatter block"

new; raw demo $'---\nname: demo\ndescription: Fine.'
fails "unclosed frontmatter" "no frontmatter block"

new; raw demo $'# Title\n\n---\nname: demo\ndescription: Fine.\n---\nBody.'
passes "frontmatter after leading lines"

new; raw demo $'---\nname: demo\n---\nBody.'
fails "description missing" "description is missing"

new; raw demo $'---\nname: demo\ndescription:\n---\nBody.'
fails "description empty" "description is empty"

new; raw demo $'---\nname: demo\ndescription:   \t \n---\nBody.'
fails "description whitespace only" "description is empty"

new; skill demo demo "x"
passes "description of 1 character"

repeat 1024 a; d1024=$REPLY
new; skill demo demo "$d1024"
passes "description of 1024 characters"

new; skill demo demo "${d1024}a"
fails "description of 1025 characters" "description is 1025 characters"

new; raw demo $'---\nname: demo\ndescription:    '"$d1024"$'  \t\n---\nBody.'
passes "description of 1024 characters plus surrounding whitespace"

repeat 1024 é; m1024=$REPLY
new; skill demo demo "$m1024"
passes "description of 1024 two-byte characters"
if (cd "$root" && LC_ALL=C "$check" >"$tmp/out" 2>"$tmp/err"); then ok; else bad "1024 two-byte characters under LC_ALL=C"; fi

new; skill demo demo "${m1024}é"
fails "description of 1025 two-byte characters" "description is 1025 characters"

with_link "See [real](references/real.md)."
passes "link to existing file"

with_link "See [refs](references)."
passes "link to existing directory"

with_link "See [real](references/real.md#section)."
passes "link with fragment"

with_link "See [a](#anchor), [b](/abs/missing), [c](https://example.invalid/x), [d](mailto:a@example.invalid)."
passes "anchor, absolute and scheme targets are skipped"

with_link "See [up](../other/SKILL.md.txt)."
passes "link outside the skill directory"

with_link "See [gone](references/gone.md)."
fails "link to missing file" "skills/demo/SKILL.md: link target 'references/gone.md' does not exist"

with_link "See [gone](references/gone.md#section)."
fails "missing file with fragment" "link target 'references/gone.md#section'"

with_link "See [real](references/real.md) and [gone](gone.md)."
fails "second link on a line is broken" "link target 'gone.md'"

with_link $'See [text that\nwraps](gone.md).'
fails "link text over two lines" "link target 'gone.md'"

with_link "See [a [nested] text](gone.md)."
fails "nested brackets in link text" "link target 'gone.md'"

with_link "See [![alt](gone.png)](references/real.md)."
fails "image inside a link" "link target 'gone.png'"

with_link $'See [gone][ref], <a href="gone.md">gone</a> and `gone.md`.\n\n[ref]: gone.md'
passes "reference, HTML and backtick forms are ignored"

with_link 'See [real](references/real.md). The closing form is `](gone.md)`.'
passes "closing bracket and target in a code span after a valid link"

with_link 'See [real](references/real.md). Then a stray ](gone.md) with no label.'
passes "closing bracket and target with no opening label"

with_link 'Write a link as `[text](gone.md)` or ``[a `tick`](gone.md)``.'
passes "link inside a code span is ignored"

with_link $'Example:\n\n```markdown\n[text](gone.md)\n```\n\n~~~\n[text](gone.md)\n~~~\n\nSee [real](references/real.md).'
passes "link inside a fenced block is ignored"

with_link $'```\n[text](gone.md)\n```\n\nSee [gone](after-fence.md) and `code` then [gone](after-span.md).'
fails "link after a fenced block is still checked" "link target 'after-fence.md'"
if grep -qF "link target 'after-span.md'" "$tmp/err"; then ok; else bad "link after a code span is not checked"; fi

with_link "See [real](references/real.md)."
echo "[gone](gone.md)" >"$root/skills/demo/references/real.md"
passes "broken link outside SKILL.md is ignored"

new; skill one wrong "First."; skill two two "Second." "[gone](gone.md)"
fails "two broken skills, first reported" "skills/one/SKILL.md: name 'wrong'"
if grep -qF "skills/two/SKILL.md: link target 'gone.md'" "$tmp/err"; then ok; else bad "two broken skills, second not reported"; fi

new; skill demo demo "A description."
passes "before adding a skill"
skill added wrong "A description."
fails "added skill is picked up" "skills/added/SKILL.md"

new; skill "two words" "two words" "A description." "[gone](gone.md)"
fails "directory name with a space" "skills/two words/SKILL.md: link target 'gone.md'"

echo "passed=$pass failed=$fail"
[ "$fail" = 0 ]
