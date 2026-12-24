#!/bin/sh
# Rung A check: a generated workspace lets the project decide its own details.
#
# The instruction files are read-only to the agent that uses them. Without this
# rule every confirmed label or setting comes back as a request to edit them;
# without its limit an agent could loosen a rule or a test by calling it a
# detail. So the templates must carry both halves, for every project type.
#
# Presence, not proof: whether an agent follows the rule stays a J-check. The
# fixture cases prove the check can say FAIL.
# Run from the package root: sh tests/test_detail_ownership.sh
# Declared in CHECKS, so check-artifact.sh A11 runs it on every package check.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
REF="$HERE/../references"
[ -d "$REF" ] || { echo "FAIL  references/ not found: $REF"; exit 1; }

W=$(mktemp -d 2>/dev/null) || { echo "BLOCKED  mktemp not found on this host"; exit 127; }
trap 'rm -rf "$W"' EXIT
trap 'rm -rf "$W"; exit 130' INT
trap 'rm -rf "$W"; exit 143' TERM

# flat <file>: the text on one line, so a phrase matches across a line wrap
flat() { tr -d '\r' < "$1" | tr '\n' ' ' | tr -s ' '; }

# need <file> <literal>...: every literal must be in the file
need() {
  f=$1; shift
  [ -f "$f" ] || { echo "FAIL  missing file: ${f##*/}"; bad=1; return; }
  flat "$f" > "$W/flat"
  for lit in "$@"; do
    if grep -qF -- "$lit" "$W/flat"; then echo "ok    ${f##*/}: $lit"
    else echo "FAIL  ${f##*/} lacks: $lit"; bad=1; fi
  done
}

# ownership <dir>: exit 1 if a half of the rule is missing
ownership() {
  dir=$1; bad=0; entry="$dir/entry-file-templates.md"
  [ -f "$entry" ] || { echo "FAIL  missing file: entry-file-templates.md"; return 1; }

  # The section alone, so a phrase elsewhere in the template cannot stand in.
  tr -d '\r' < "$entry" | awk '/^### Who Decides What/{q = 1} q && /^### Entry Point Routing/{exit} q' \
    > "$W/section.md"
  [ -s "$W/section.md" ] || { echo "FAIL  entry-file-templates.md has no Who Decides What section"; return 1; }
  if grep -q '^\[' "$W/section.md"; then
    echo "FAIL  Who Decides What is conditional: every project type needs it"; bad=1; fi
  need "$W/section.md" \
    "decide the product details" \
    "counts only once the user confirms it" \
    "propose no edit here" \
    "a gate, a limit or a target, or you cannot tell" \
    "this wins over the rule above" \
    "not merged or released until the rule here has changed" \
    "Rules touched: none"
  need "$entry" \
    "except over product details, which the next section settles" \
    "From then on the project's confirmed documents decide the product details" \
    "and the checks it adds to the test plan" \
    "| Project documents decide product details only, never a rule, a gate or a target |"
  need "$dir/memory-template.md" \
    "surface to user, except over product details"
  need "$dir/agent-file-templates.md" \
    "Product details stay out of the entry files"
  need "$dir/execution-steps.md" \
    "| Detail ownership carried |"
  return "$bad"
}

pass=0; fail=0
# expect <case> <want: pass|fail> <literal> <dir>
expect() {
  out=$(ownership "$4" 2>&1); rc=$?
  got=pass; [ "$rc" -eq 0 ] || got=fail
  if [ "$got" = "$2" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then
    echo "ok    $1 -> $got, saw \"$3\""; pass=$((pass + 1))
  else
    echo "FAIL  $1 -> got $got (want $2)"
    printf '%s\n' "$out" | grep -v '^ok' | sed 's/^/        /'
    fail=$((fail + 1))
  fi
}

# fixture <name> <sed script>: the shipped templates with one defect
fixture() {
  mkdir "$W/$1"
  for f in entry-file-templates memory-template agent-file-templates execution-steps; do
    cp "$REF/$f.md" "$W/$1/$f.md"
  done
  sed "$2" "$REF/entry-file-templates.md" > "$W/$1/entry-file-templates.md"
}

expect "1 shipped templates" pass "Rules touched: none" "$REF"

fixture f2 's/^### Who Decides What/### Something Else/'
expect "2 section removed" fail "has no Who Decides What section" "$W/f2"

fixture f3 's/this wins over/this follows/'
expect "3 limit no longer wins" fail "lacks: this wins over the rule above" "$W/f3"

fixture f4 's/^### Who Decides What/&\
[A1 = A ONLY]:/'
expect "4 limited to one project type" fail "is conditional" "$W/f4"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
