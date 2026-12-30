#!/bin/sh
# An existing instruction file is never edited live: the new version waits in
# .tmp/instruction-update/ and the user runs one copy command.
#
# Part 1 (rung O) extracts the snippet and both copy commands verbatim from
# references/instruction-update.md -- never a copy kept here -- and runs them on
# throwaway projects. The must-fail cases (a live file edited, deleted or created
# after staging, a copy not run, nothing staged) prove the snippet can say FAIL.
# Part 2 (rung A) checks that every step that writes, clears or describes these
# files says the same thing. Presence, not proof: whether an agent obeys is a
# J-check.
# Run from the package root: sh tests/test_instruction_update.sh
# Declared in CHECKS, so check-artifact.sh A11 runs it on every package check.
set -u
PKG=$(cd "$(dirname "$0")/.." && pwd)
MOD="$PKG/references/instruction-update.md"
[ -f "$MOD" ] || { echo "FAIL  module not found: references/instruction-update.md"; exit 1; }
W=$(mktemp -d 2>/dev/null) || { echo "BLOCKED  mktemp not found on this host"; exit 127; }
trap 'rm -rf "$W"' EXIT
trap 'rm -rf "$W"; exit 130' INT
trap 'rm -rf "$W"; exit 143' TERM

pass=0; fail=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
no() { echo "FAIL  $1"; fail=$((fail + 1)); }

fence() { # fence <heading> <language>: the first such fence under the heading
  tr -d '\r' < "$MOD" | awk -v h="### $1" -v l="\`\`\`$2" \
    '$0 == h {on = 1; next} on && /^### /{exit} on && !p && $0 == l {p = 1; next} p && /^```$/{exit} p'
}
fence "Snippet" sh > "$W/snippet.sh"
[ -s "$W/snippet.sh" ] || { echo "FAIL  no sh fence under '### Snippet'"; exit 1; }
. "$W/snippet.sh"

# says <name> <expected exit> <literal> <command>...
says() {
  n=$1; want=$2; lit=$3; shift 3
  out=$("$@" 2>&1); got=$?
  if [ "$got" -eq "$want" ] && printf '%s\n' "$out" | grep -qF -- "$lit"; then ok "$n: $lit"
  else no "$n: wanted exit $want and '$lit', got exit $got: $out"; fi
}
# project <name>: a workspace with two entry files, a companion and a memory file
project() {
  P="$W/$1"; mkdir -p "$P/.workflow-references"; cd "$P" || exit 1
  echo old > CLAUDE.md; echo old > AGENTS.md; echo memory > MEMORY.md
  echo old > .workflow-references/GIT_WORKFLOW.md
}
staged() { # stage the three files and change them
  iu_stage CLAUDE.md AGENTS.md .workflow-references/GIT_WORKFLOW.md > /dev/null
  for f in CLAUDE.md AGENTS.md .workflow-references/GIT_WORKFLOW.md; do echo new > "$U/files/$f"; done
}
copy_command() { # copy_command <language>: the shipped line, pointed at this project
  dir=$P; [ "$1" = powershell ] && command -v cygpath > /dev/null 2>&1 && dir=$(cygpath -m "$P")
  fence "Copy command" "$1" | sed "s|<project>|$dir|g"
}

project live; staged
if [ "$(cat CLAUDE.md AGENTS.md .workflow-references/GIT_WORKFLOW.md | sort -u)" = old ]
then ok "staging leaves every live file as it was"; else no "staging changed a live file"; fi
says "ready" 0 "READY" iu_ready
says "copy not run yet" 1 "DIFFERS CLAUDE.md" iu_applied
says "a waiting update is not replaced" 1 "WAITING" iu_stage CLAUDE.md
copy_command bash > "$W/copy.sh"
if [ -s "$W/copy.sh" ] && sh "$W/copy.sh"; then ok "Bash copy command runs"; else no "Bash copy command"; fi
says "after the Bash copy" 0 "APPLIED" iu_applied
[ "$(cat MEMORY.md)" = memory ] && ok "MEMORY.md untouched" || no "MEMORY.md changed"
[ ! -e GEMINI.md ] && ok "a deleted copy is not restored" || no "GEMINI.md came back"

project edited; staged; echo mine > AGENTS.md
says "live file edited after staging" 1 "STALE AGENTS.md" iu_ready
project deleted; staged; rm AGENTS.md
says "live file deleted after staging" 1 "STALE AGENTS.md" iu_ready
project added; iu_stage CLAUDE.md > /dev/null; echo new > "$U/files/GEMINI.md"
says "a new file is named" 0 "NEW GEMINI.md" iu_ready
echo mine > GEMINI.md
says "a new file that exists by now" 1 "STALE GEMINI.md" iu_ready
project "with space"; staged
says "a path with a space" 0 "READY" iu_ready
copy_command bash > "$W/copy.sh"; sh "$W/copy.sh"
says "copy into a path with a space" 0 "APPLIED" iu_applied
project empty
says "nothing staged" 1 "NOTHING STAGED" iu_ready
says "nothing staged, after" 1 "NOTHING STAGED" iu_applied

PS=$(command -v pwsh || command -v powershell || true)
if [ -n "$PS" ]; then
  project pwsh; staged
  "$PS" -NoProfile -NonInteractive -Command "$(copy_command powershell)" > /dev/null 2>&1
  says "after the PowerShell copy" 0 "APPLIED" iu_applied
else echo "BLOCKED  PowerShell copy command: no pwsh on this host"; fi

# Part 2 -- the wiring
need() { # need <file> <literal>...
  f=$1; shift
  tr -d '\r' < "$PKG/$f" | tr '\n' ' ' | tr -s ' ' > "$W/flat"
  for lit in "$@"; do
    if grep -qF -- "$lit" "$W/flat"; then ok "$f: $lit"; else no "$f lacks: $lit"; fi
  done
}
need SKILL.md "references/instruction-update.md" "Never edited live" "copy command"
need references/execution-steps.md "### Step 3a" "references/instruction-update.md" "Waiting for your copy"
need references/entry-file-templates.md ".tmp/instruction-update/files/" "one copy command" \
  "The user runs it" "waits for the user's copy"
need references/agent-file-templates.md "waits for the user's copy"
need references/git-workflow-template.md "waits for the user's copy"
need scripts/build-single-file.sh "references/instruction-update.md"
if grep -q "will show a diff for confirmation before writing" "$PKG/SKILL.md"
then no "SKILL.md still writes a sync to the live files"; else ok "the sync no longer writes live files"; fi

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
