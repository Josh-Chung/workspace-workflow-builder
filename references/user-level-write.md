---
id: user-level-write
scope: "Writing the managed personal-defaults block into a user-level instruction file: the Home-tier procedure, the sandbox fallback, the validation table and the validation snippet"
read-when: "Phase 5 Step 3b, only when U1 != A"
depends-on: [user-level-files]
priority: P1
tags: [user-level, home-folder, validation, risk-tiers]
---

# User-level Instruction Files - Write and Validate

> Phase 5 Step 3b in full. The questions, target resolution (`wwb_resolve`),
> the block template and the **Edge Cases** table this file names are in
> `references/user-level-files.md`, read in Phase 4.

## Contents

- Write procedure (Home tier)
- Validation: the check table and the snippet

---

## Write Procedure - Phase 5 Step 3b (🟠 Home Tier)

Runs after the workspace files are written (Mode C: right after the plan is
confirmed). Targets that `wwb_resolve` reported as one file (`same-file:`) are
one target here: written once. An Other target that failed the write gate
skips this procedure and goes to the paste file, as in a sandbox. For each
remaining U1 target, in order:

1. **Write the checks first.** Load the validation snippet below. Before
   writing, `wwb_check` on the untouched target must already fail on the
   markers line (the block is not there yet) - that is the red bar.
2. **Save a pre-image** outside the workspace and the home folder:
   `PRE=$(mktemp)`, then `cp "$TARGET" "$PRE"` if the target exists (an absent
   target keeps the empty pre-image).
3. **Compose by marker state:**

   | Target state | Action |
   |---|---|
   | Absent | New file containing the block only (create the folder if missing) |
   | Exists, no markers, a `## Gemini Added Memories` line | Insert before that line: the block, one blank line, then the heading. After it, Gemini CLI's older memory tool would save the next fact inside the markers |
   | Exists, no markers | Append one blank line, then the block, at the end |
   | Exists, one BEGIN then one END | Replace the lines between the markers, markers kept. Any line in the old block that this skill did not write (a memory tool may have saved it there) is shown and, on approval, moved below END - never dropped |
   | Any other marker state | Stop - see Edge Cases |

   Edit the file in place (a symlink stays a symlink), keep its line endings
   (CRLF stays CRLF), and write UTF-8 without BOM unless the file already had one.
4. **Show the full diff and confirm per file - even for a new file.** The
   change reaches every project on the machine, so the green-tier auto-write
   never applies here.
5. **Validate** with `wwb_check "$TARGET" "$PRE"` and `wwb_gemini_order "$TARGET"`
   on every target; `wwb_codex_size` on the Codex target (Mode C: the home
   file alone); `wwb_file_cap "$TARGET" 24000` on the Gemini target. Then
   delete `$PRE`. Once every target is written, run `wwb_same_block` over all
   of them when there are two or more.

**Sandbox / CI:** never write to the home folder - a sandbox home is not the
user's. Write the block alone to `user-level-personal-defaults.proposed.md` in
the workspace (Mode C: the current folder), list the target paths, and give
the user this next step for their own machine: rerun Step 3b locally, or,
when the target has no markers yet, append it with
`{ printf '\n'; cat user-level-personal-defaults.proposed.md; } >> ~/.claude/CLAUDE.md`
(same for each target - except a file with a `## Gemini Added Memories` line,
where the block is pasted above that heading), then run the validation snippet.

### Validation

| Rung | Check | On failure |
|---|---|---|
| A | Exactly one BEGIN line, then one END line | Stop; Edge Cases |
| A | Text outside the markers unchanged against the pre-image (ignoring trailing blank lines and the one blank line after END) | Restore from `$PRE`; redo step 3 |
| A | Line endings and byte-order mark unchanged | Rewrite in the file's own style |
| A | Block is pure ASCII | Rewrite the offending line in ASCII |
| A | Block names no workspace path | Move that line to the project's files |
| A | Every target: the block sits before any `## Gemini Added Memories` line | Move the block above that heading; redo step 3 |
| A | Two or more targets: every block identical (line endings aside) | Rewrite all from one composed block |
| A | Codex: the user-level `AGENTS.md` plus the project's root `AGENTS.md` under 32,768 bytes. Mode C: the home file alone, with the bytes it leaves for project files reported | Warn; Edge Cases (combined size) |
| A | Gemini: the target within 24,000 bytes, where Antigravity cuts a rule file | Warn; offer to trim the block, or name the user's own text as the bulk |
| A | U3 != A: the block has one `### Decision Support` line; U3 = A: none | Recompose the block from the U3 answer |
| J | Every block line passes the scope test | Move failing lines to the project's files |
| J | Decision Support: every model, route and setting it names is a U3 answer, each setting names its runtime, and each round present keeps its fallback line | Recompose from the U3 answers; never fill a blank with a guess |
| J | No block line contradicts the user's text outside the markers, the generated project file (Modes A and B), or a file `antigravity-also-loads:` named (Gemini) | Ask which wins; change only the block |
| O | Claude Code: in a new session, `/context all` lists the user-level `CLAUDE.md` under "Memory files" - PASS only with that path quoted | BLOCKED (Requires User Verification) until the user reports it |
| O | Codex: `codex --ask-for-approval never "Summarize the current instructions."` quotes the "Working language" line - PASS only with that line quoted. A model summary is weak evidence; `codex -c log_dir=./.codex-log` and `./.codex-log/codex-tui.log` are stronger | BLOCKED (Requires User Verification) until the user reports it |
| O | Gemini CLI: in a new session, `/memory show` prints the "Working language" line - PASS only with that line quoted. Antigravity CLI: `/context` lists the target's path - PASS only with that path quoted | BLOCKED (Requires User Verification) until the user reports it |
| O | Other: in a new session, the runtime quotes the "Working language" line when asked what its instructions say, or its own command lists the file - PASS only with the line or path quoted. This is the only proof the user-stated path is right | BLOCKED (Requires User Verification) until the user reports it |

#### Validation snippet

```sh
# POSIX sh (bash, zsh, Git Bash on Windows). Read-only: inspects, never writes.
WWB_B='<!-- BEGIN workspace-workflow-builder: personal-defaults -->'
WWB_E='<!-- END workspace-workflow-builder: personal-defaults -->'

# Block lines, markers included; CR stripped.
wwb_block() {
  tr -d '\r' < "$1" | awk -v b="$WWB_B" -v e="$WWB_E" '$0 == b {s = 1} s {print} $0 == e {s = 0}'
}
# Lines outside the markers; CR stripped; trailing blank lines dropped, and the
# one blank line after END (the separator a mid-file insert adds) skipped.
wwb_outside() {
  tr -d '\r' < "$1" | awk -v b="$WWB_B" -v e="$WWB_E" '
    $0 == b {s = 1}
    !s && !(k && $0 == "") {a[++n] = $0}
    {k = 0}
    $0 == e {s = 0; k = 1}
    END {while (n > 0 && a[n] == "") n--; for (i = 1; i <= n; i++) print a[i]}'
}
# Exactly one BEGIN, then exactly one END.
wwb_markers() {
  tr -d '\r' < "$1" | awk -v b="$WWB_B" -v e="$WWB_E" '
    $0 == b {nb++; if (ne) bad = 1}
    $0 == e {ne++; if (!nb) bad = 1}
    END {exit !(nb == 1 && ne == 1 && !bad)}'
}
# Line-ending style: lf, crlf, or mixed. Counted on raw bytes with tr, because
# some awk and grep builds (Git Bash) drop CR before a pattern can see it.
wwb_eol() {
  cr=$(( $(tr -cd '\r' < "$1" | wc -c) )); lf=$(( $(tr -cd '\n' < "$1" | wc -c) ))
  if [ "$cr" -eq 0 ]; then echo lf; elif [ "$cr" -eq "$lf" ]; then echo crlf; else echo mixed; fi
}
wwb_has_bom() { [ "$(head -c 3 "$1" | od -An -tx1 | tr -d ' \n')" = "efbbbf" ]; }

# $1 = target after writing, $2 = its pre-image (empty if it did not exist).
wwb_check() {
  rc=0
  if wwb_markers "$1"; then echo "[OK] markers: one BEGIN, one END, in order"
  else echo "[FAIL] markers: need exactly one BEGIN line, then one END line"; rc=1; fi
  if [ "$(wwb_outside "$1")" = "$(wwb_outside "$2")" ]; then echo "[OK] text outside the markers unchanged"
  else echo "[FAIL] text outside the markers changed"; rc=1; fi
  got=$(wwb_eol "$1"); want=any; [ -s "$2" ] && want=$(wwb_eol "$2")
  if [ "$got" = "$want" ] || { [ "$want" = any ] && [ "$got" != mixed ]; }; then
    echo "[OK] line endings unchanged ($got)"
  else echo "[FAIL] line endings changed: $want -> $got"; rc=1; fi
  a=0; wwb_has_bom "$1" && a=1; p=0; wwb_has_bom "$2" && p=1
  if [ "$a" = "$p" ]; then echo "[OK] byte-order mark unchanged"
  else echo "[FAIL] byte-order mark changed"; rc=1; fi
  if wwb_block "$1" | LC_ALL=C grep -q '[^[:print:][:space:]]'; then
    echo "[FAIL] block is not pure ASCII"; rc=1
  else echo "[OK] block is pure ASCII"; fi
  if wwb_block "$1" | grep -Eq '\.workflow-references/|GIT_WORKFLOW\.md'; then
    echo "[FAIL] block names a workspace path"; rc=1
  else echo "[OK] block names no workspace path"; fi
  return "$rc"
}
# Two or more targets: every block must match the first (line endings aside).
wwb_same_block() {
  first=$(wwb_block "$1"); shift; rc=0
  for f in "$@"; do
    [ "$(wwb_block "$f")" = "$first" ] || { echo "[FAIL] blocks differ: $f"; rc=1; }
  done
  [ "$rc" -eq 0 ] && echo "[OK] blocks identical"
  return "$rc"
}
# Every target: the block must come before any "## Gemini Added Memories" line.
# Gemini CLI's older save_memory ends that section at the next "## " line, so
# a block after the heading would get the next saved fact inside its markers.
wwb_gemini_order() {
  if tr -d '\r' < "$1" | awk -v b="$WWB_B" '
    $0 == "## Gemini Added Memories" && !seen {mem = 1}
    $0 == b {seen = 1; if (mem) bad = 1}
    END {exit bad}'; then echo "[OK] block sits before any '## Gemini Added Memories' line"
  else echo "[FAIL] block sits after '## Gemini Added Memories': the next saved fact lands inside the markers"; return 1; fi
}
# Codex: $1 = home AGENTS.md (or AGENTS.override.md), $2 = project root AGENTS.md.
# Mode C has no project file: pass $1 alone for the budget it leaves.
wwb_codex_size() {
  lim=${3:-32768}
  if [ -z "${2:-}" ]; then
    n=$(( $(wc -c < "$1") ))
    if [ "$n" -lt "$lim" ]; then echo "[OK] home AGENTS.md is $n bytes: $((lim - n)) bytes left for project AGENTS.md files"
    else echo "[WARN] home AGENTS.md alone is $n bytes >= $lim: Codex may drop every project file"; return 1; fi
    return 0
  fi
  total=$(( $(wc -c < "$1") + $(wc -c < "$2") ))
  if [ "$total" -lt "$lim" ]; then echo "[OK] combined AGENTS.md size $total < $lim bytes"
  else echo "[WARN] combined AGENTS.md size $total >= $lim bytes: Codex may drop the project file"; return 1; fi
}
# A one-file cap: $1 = file, $2 = limit in bytes (Gemini target: 24000).
wwb_file_cap() {
  n=$(( $(wc -c < "$1") ))
  if [ "$n" -le "$2" ]; then echo "[OK] $1 is $n bytes, within the $2-byte cap"
  else echo "[WARN] $1 is $n bytes, over the $2-byte cap: the runtime may cut it"; return 1; fi
}
```
