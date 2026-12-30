---
id: instruction-update
scope: "Changing instruction files that already exist: stage the new versions, check them, let the user copy them, verify, clean up"
read-when: "Phase 5 Step 3a, and every Phase 6 sync: whenever an instruction file already exists in the workspace"
depends-on: [execution-steps]
priority: P0
tags: [instruction-files, staging, copy, sync]
---

# Instruction Update - Stage, Check, Copy

> An instruction file that already exists is never edited live. The skill writes
> the new version to a waiting folder; the user reads it and runs one copy
> command. The live file changes only by the user's own action.

**Why:** the generated files tell every agent that they are read-only. An agent
that edits them when a skill asks, and not otherwise, has two rules to choose
between. This way there is one.

### When it applies

| Situation | Do |
|-----------|-----|
| No instruction file exists yet | Create them directly (Step 2). There is nothing to protect |
| At least one exists, whoever wrote it | Stage the whole set here, new files included, so the rules change together and never half |
| `MEMORY.md`, `README.md`, project files | Not instruction files: Step 2 and Step 3 as usual |
| A user-level file (U1) | Step 3b and `user-level-write.md`, not here |
| An instruction file should be deleted | A copy cannot delete. Give the user the delete command, separately, with the reason |
| Sandbox or CI, nobody can answer | Emit patch files as Step 3 describes: `.tmp/` does not outlive the run |

Instruction files are `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, any other entry
file the workspace uses, and everything in `.workflow-references/`.

### Procedure

Run every command from the project root.

1. **Protect the folder.** `git check-ignore -q .tmp/x` must succeed. If not,
   propose the `.tmp/` line for `.gitignore` first (Step 3). No git: skip this.
2. **Stage.** Run `iu_stage <path>...` once, naming every existing file that will
   change.
   `WAITING` means an earlier update was never copied: show it, and ask whether
   to continue it or reject it. Never replace it silently.
3. **Write** the new versions in `.tmp/instruction-update/files/`, each at its
   normal relative path. Add new files there too. Leave out a copy the user
   deleted, such as `GEMINI.md`: the copy would restore it.
4. **Validate** the staged files with the Step 2 validations, run inside
   `files/`. The entry files must be byte-identical there.
5. **Check** with `iu_ready`. Continue only on `READY`.
6. **Show the user:** the diff (`git diff --no-index` on `base/` and `files/`),
   what agents will do differently, every `NEW` file, and any live file with
   uncommitted changes, because Git cannot bring those back.
7. **Give one copy command** for the user's shell, with the real project path
   filled in. Then stop and wait. A yes to the diff approves the content; the
   copy is still the user's. Only when the user asks you to run it, or sends the
   command itself as a message, run exactly that command and nothing else.
   If time has passed since step 5, run `iu_ready` again first.
8. **Verify** with `iu_applied`. On `APPLIED`, delete
   `.tmp/instruction-update/`, report it, and suggest a new session: the loaded
   rules are still the old ones. On `DIFFERS`, name the files and stop.

| Result | Meaning | Do |
|--------|---------|-----|
| `STALE <path>` | The live file changed after staging, and a copy would erase that change | Do not give the command. Show the newer edit. Delete the folder, stage again from the live files, and write the new versions with that edit kept |
| The user wants changes | Not approved yet | Edit the staged files, then repeat from step 4 |
| The user rejects it | - | Delete the folder and say so |

**The folder waits for the user's copy.** Clearing temp files before a commit or
at the end of a task skips it until the user copies or rejects the update.

### Copy command

```bash
cp -R "<project>/.tmp/instruction-update/files/." "<project>/"
```

```powershell
Copy-Item -Path "<project>/.tmp/instruction-update/files/*" -Destination "<project>/" -Recurse -Force
```

### Snippet

```sh
# POSIX sh (bash, zsh, Git Bash on Windows). Run from the project root.
# Writes only inside .tmp/instruction-update/: base/ holds the live versions as
# they were at staging, files/ the new ones.
U=.tmp/instruction-update

iu_stage() { # iu_stage <path>...
  if [ -d "$U" ]; then echo "WAITING an earlier update is in $U"; return 1; fi
  mkdir -p "$U/base" "$U/files" || return 1
  for p in "$@"; do
    [ -f "$p" ] || { echo "SKIP $p does not exist"; continue; }
    mkdir -p "$U/base/$(dirname "$p")" "$U/files/$(dirname "$p")"
    cp "$p" "$U/base/$p" && cp "$p" "$U/files/$p" && echo "STAGED $p"
  done
}

iu_list() { # every staged file, one relative path per line
  [ -d "$U/files" ] && (cd "$U/files" && find . -type f | sed 's|^\./||' | sort)
}

iu_ready() { # exit 0 only when no live file changed since staging
  [ -n "$(iu_list)" ] || { echo "NOTHING STAGED"; return 1; }
  if iu_list | {
    stale=0
    while IFS= read -r p; do
      if [ -f "$U/base/$p" ]; then
        cmp -s "$U/base/$p" "$p" || { echo "STALE $p"; stale=1; }
      elif [ -e "$p" ]; then echo "STALE $p"; stale=1
      else echo "NEW $p"; fi
    done
    [ "$stale" -eq 0 ]
  }; then echo "READY"; else return 1; fi
}

iu_applied() { # exit 0 only when every staged file is live, byte for byte
  [ -n "$(iu_list)" ] || { echo "NOTHING STAGED"; return 1; }
  if iu_list | {
    differs=0
    while IFS= read -r p; do
      cmp -s "$U/files/$p" "$p" || { echo "DIFFERS $p"; differs=1; }
    done
    [ "$differs" -eq 0 ]
  }; then echo "APPLIED"; else return 1; fi
}
```
