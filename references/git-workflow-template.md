---
id: git-workflow-template
scope: "GIT_WORKFLOW.md template: dual-track Solo+Team git standards, branching, commits, CI, agent decision policy"
read-when: "Phase 4 plan document generation -- Category B git workflow generation"
depends-on: [agent-file-templates]
priority: P1
tags: [templates, git-workflow, generation, category-b]
---

#### `.workflow-references/GIT_WORKFLOW.md` - Git Standards & Agent Git Responsibilities

> **Structure note:** this template is generated at `.workflow-references/GIT_WORKFLOW.md`
> within the project. It mirrors the dual-track (Solo + Team) structure.
> Part A (Shared Core) is always included. Parts B-E are conditionally
> included based on elicitation variables A2, A3, A4, A5, B5, B6. Adapt
> CI config to the tech stack from A1.
>
> **Two companions are always generated beside it**, so an agent does not read
> rare procedures at every commit: `.workflow-references/git-setup.md` (from
> `git-setup-template.md`) and `.workflow-references/git-recovery.md` (from
> `git-recovery-template.md`).

````markdown
# Git Workflow & Best Practices (Solo + Team)

**Dual-track:** Solo (speed + safety) and Team (+ branch protection, review,
CI). Solo projects follow the Shared Core so they can graduate to Team mode
without rework.

**Reading guide:** check entry file's Git mode. Read Part A (Shared Core) +
your mode's part (B=Solo, C=Team). Skip the other. Part D = adoption priority.
Part E = Agent Decision Policy (skip if mode already declared).

---

## Part A - Shared Core (Both Modes)

**Git boundary (governs every rule in this file, both modes):** push, merge,
and branch deletion are user-approved actions. The agent proposes the action
and names the exact command; the user runs or approves it. Where a rule below
reads "push", "merge", or "delete the branch", read it as "propose it, then act
on approval" -- never as licence to act unprompted. Local-only work (branch,
stage, commit) needs no approval and should stay frequent.

**Exception -- updating from the remote (A.9):** `git fetch`, and a
fast-forward of a clean branch to commits the remote already has, need no
approval: they lose nothing and create nothing. Report what came in. A rebase
or a real merge is not a fast-forward and keeps the approval step.

**Exception -- a merged local branch (A.7.2):** deleting it needs no approval, because its
commits are already in the branch it went into.

### A.0 Default Branch Name Convention

`main` in this file means the repository's real default branch. Detect it once
per session; never assume the name, and never create a branch called `main`
because these rules mention it.

1. `git symbolic-ref --short refs/remotes/origin/HEAD`, without `origin/`.
2. If that fails and `gh auth status` succeeds:
   `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`.
3. If both fail: the only one of `main` / `master` / `trunk` that exists locally.
4. Still ambiguous: ask the user once and remember it for the session.

### A.1 Repository Initialization

New repository, or a `.gitignore` or `.gitattributes` is missing -> read
`git-setup.md` A.1, before the first commit.

### A.2 Commit Often, Commit Small

- Save changes (make a commit) frequently.
- Only include related changes in a single commit. **One commit = one logical
  change** - that is what makes review and revert easy.
- **Rule of thumb:** every time a small task (a new function, a bug fix, a doc
  update) is finished, make a commit.
- **Before each commit:** run the temp-file clear pass (Section A.8) so
  scratch files never enter history.

### A.3 Commit Message Format - Conventional Commits

Use the **Conventional Commits** convention everywhere.

[A5 = C ONLY]: It is the same format the project's root-level `CHANGELOG.md`
rule (in the root agent workflow file: `CLAUDE.md` / `AGENTS.md` /
`GEMINI.md`) requires, so following it here keeps git history and the changelog
aligned by construction.

**Format:**

```
<type>(<scope>): <short description in imperative mood, <=72 chars>

[optional body: explain what and why, not how]

[optional footer: related issue, breaking change]
```

**Allowed types:**

| Type | Use for |
|------|---------|
| `feat` | New feature |
| `fix` | Bug fix |
| `refactor` | Refactor that is not a feat or a fix |
| `docs` | Documentation only |
| `test` | Add or change tests |
| `chore` | Build, deps, tooling, housekeeping |

**Golden rules:**
- Imperative mood: "add", not "added" or "adds".
- Describe **what** and **why**, not how. The diff already shows how.
- Subject line <=72 characters. Wrap the body at ~100.

[A5 = C ONLY]: any commit paired with a `CHANGELOG.md` entry must include
`scope` - the changelog entry header format requires it.

### A.4 Branch Naming Convention

| Purpose | Format | Example |
|---------|--------|---------|
| New feature | `feature/<short-description>` | `feature/user-login` |
| Bug fix | `fix/<short-description>` | `fix/login-redirect` |
| Documentation | `docs/<short-description>` | `docs/api-guide` |
| Refactor | `refactor/<short-description>` | `refactor/auth-module` |
| Urgent prod fix | `hotfix/<short-description>` | `hotfix/payment-crash` |

[A4 = B ONLY]:
| Release | `release/<version>` | `release/v2.1.0` |

Branch names use kebab-case, stay short, and never include personal
identifiers (no `josh/...`).

### A.5 Branches Have Short Lives

- A branch exists to deliver **one** logical change. Once merged, delete the
  local branch (Section A.7.2).
- Long-lived feature branches accumulate conflicts. If a branch is older than a
  week, ask the user: ship it, or, if unpushed, bring it up to date (A.9).
- **If a branch name does not fit the work** -> not pushed: propose
  `git branch -m <new-name>`; pushed: keep the name.
- The `main` branch is always the source of truth for "what works."

### A.6 Push to a Remote (Backup)

- Push your local repo to a remote (GitHub/GitLab) - at minimum once at the end
  of every working session.
- A commit that only exists on your laptop is not backed up. Push is the
  cheapest insurance available.
- **The agent proposes the push; the user runs or approves it** (Git boundary).
- Update from the remote before proposing any push (A.9).

### A.7 Bug-Fixing Workflow (Mandatory)

This section is referenced by name from `CLAUDE.md`. Follow it for every bug
fix in every mode.

#### A.7.1 Branch From the Branch That Contains the Bug

- Never fix a bug directly on the active branch, and never jump to `main` by
  default just because the task is a bug fix.
- First, identify the branch that actually contains the bug:
  - `git branch --show-current`
  - If unclear, inspect the branch graph before editing:
    `git log --decorate --graph --oneline --all -n 30`
- If the bug is on your current working branch, create the fix branch **from
  that branch**: `git checkout -b fix/name-of-the-bug`.
- Only start the fix branch from `main` when the bug truly belongs to `main` or
  you explicitly intend to patch `main`.
- After the fix is complete, merge the fix branch back into the branch it came
  from. **Do not** automatically merge every fix to `main`.

#### A.7.2 Merge Back and Clean Up Branches

**A merged local branch:** after a merge the user approved, delete it without asking if
`<target>`, the branch it went into, is pushed (or has no remote) and
`git merge-base --is-ancestor <branch> <target>` exits 0. Use `git branch -d`, never `-D`.
Run the check first: `-d` alone also deletes a pushed branch that was never merged.
Report the tip SHA. Ask before deleting any other branch, such as one on the remote.

- Review merged local branches: `git branch --merged <parent-branch>`. The same rule
  covers the intermediate branches between `main` and the updated parent.
- **Never delete:**
  - `main`
  - the branch you are currently on
  - any branch with unmerged commits -- unless the user asks for that branch by
    name, in which case report what is on it, delete with `-D`, and give the
    tip SHA so the reflog can still recover it

**A squash-merged branch looks unmerged:** `main` holds one new commit instead of
the branch's own, so `git branch -d` refuses. Run
`gh pr view <n> --json state,headRefOid`. State `MERGED` and `headRefOid` equal to
the local tip: propose `git branch -D <branch>` and give the tip SHA. Otherwise
treat it as unmerged. Later work starts on a new branch.

Goal: keep the branch chain readable, avoid dead merged branches, and always
make it obvious which branch currently owns the ongoing work.

#### A.7.3 Useful Bug-Hunting Tools

| Tool | When | Quick usage |
|------|------|-------------|
| `git stash` | Need to switch branches mid-work | `git stash` -> fix bug -> switch back -> `git stash pop` |
| `git bisect` | Regression somewhere in N commits | `git bisect start` -> mark `bad`/`good` -> binary search -> `git bisect reset` |
| `git blame` | Unknown reason for a code line | `git blame <file>` shows commit + date per line |

### A.8 Temp File Clearing (Commit Gate + Task End)

Scratch files never enter history and never outlive the task.

| Condition | Action |
|-----------|--------|
| Staging for a commit | Stage by path, not `git add .` or `git add -A`. Then read `git diff --cached` in full and unstage whatever this change does not need: a secret, generated output, an unrelated edit |
| A large file is staged (about 5 MB or more), or a binary that will change often | Ask before committing: every version stays in every clone, even after deletion. Offer Git LFS (must match the code version), a release (finished product), or storage outside the repository. GitHub warns above 50 MiB and blocks above 100 MiB |
| Before every commit | Delete the temp files this run created (default location `.tmp/`), then read `git status --porcelain`: a staged temp path is unstaged (`git restore --staged <path>`) and deleted before the commit |
| Task finished (with or without a commit) | Run the same clear pass; report what was removed, or state that none were created |
| A stray file this run did not create | Never delete it -- list it and ask the user |
| Deliverables, source, docs, `MEMORY.md` | Never temp; the clear pass never touches them |
| `.tmp/instruction-update/` | It waits for the user's copy or rejection |

### A.9 Update From the Remote Before Building on a Branch

Another device, session, or contributor can push to the remote at any time.
Work built on a copy the remote has moved past starts from an old commit, and
the gap surfaces late -- as a rejected push or a merge conflict. Compare with
the remote at every moment new work gets its base.

**When:** the first git operation of a session; before cutting a branch from
`main`; before merging into `main` or opening a PR; before proposing a push.
The comparison runs on the branch about to be built on, merged into, or pushed
-- `<branch>` below. No remote configured: skip this section (A.6 covers it).

**Compare (read-only):**

```
git fetch --prune origin
git rev-list --left-right --count <branch>...origin/<branch>
```

The output is `<ahead> <behind>`: commits only here, then commits only on the
remote. "Clean" below means `git status --porcelain --untracked-files=no`
prints nothing.

| State | Action |
|-------|--------|
| `0 0` -- up to date | Proceed |
| `N 0` -- ahead only | Proceed; the N commits are unpushed (A.6) |
| `0 N` -- behind, clean | Fast-forward, no approval needed (Git boundary): `git merge --ff-only --no-overwrite-ignore origin/<branch>` on `<branch>`, or `git fetch origin main:main` to move `main` while another branch is checked out (it refuses anything but a fast-forward). Report the incoming commits, then proceed |
| `0 N` -- behind, uncommitted changes | Stop. Report the incoming commits (`git log --oneline <branch>..origin/<branch>`) and the changed files; propose committing first, then the fast-forward. Never stash or discard changes on your own initiative |
| `N M` -- diverged | Stop and report both sides (`git log --oneline origin/<branch>..<branch>` and `git log --oneline <branch>..origin/<branch>`). Count the local commits no remote has: `git rev-list --count <branch> --not --remotes`. Equal to N: propose `git rebase --rebase-merges origin/<branch>`, which replays them on the newest remote commit. Fewer than N: some are already pushed to another branch, and a rebase would copy them -- propose `git merge origin/<branch>` instead. Act on approval |
| A local branch cut from an older `main` | After `main` is current: unpushed, propose `git rebase --rebase-merges main` (without the option, merges inside the branch are lost); already pushed, leave it -- the merge into `main` (B.2, or the PR in Team mode) brings it up to date |
| A rebase or merge stops on a conflict | Stop and list the conflicting files; never resolve one without showing it. Name each side by its branch and show its content; never choose by the words "ours" and "theirs". They change places: in a merge "ours" is the current branch, in a rebase "theirs" is the user's own work. `git rebase --abort` or `git merge --abort` returns to the state before |
| A rebase has finished | Its commits are new combinations nobody has tested: run the checks again before proposing a merge or push |
| `git fetch` fails (offline, no access) | Say so: the remote state is unknown. Local work may continue; compare again before any merge or push |
| A push is rejected (`fetch first` or `non-fast-forward`) | The remote moved since the last comparison: run this section again. Never force-push |
| A hook or a server rule refuses a commit or push | Stop. The refusal is a question, not an obstacle: show its message and any commits that would be lost, then ask. Never add `--no-verify` or switch a protection off on your own initiative, even when the message suggests it |

**Never:** a plain `git pull` (on a diverged branch it can create an unplanned
merge commit -- use the comparison and the table above), or `git push --force`
to `main`.

**Workflow files changed on the remote (after every `git fetch`):** the user hears
about it before the update. Run for `<branch>`, and for `main` if it is another branch:

```
git diff --name-status <branch>...origin/<branch> -- CLAUDE.md AGENTS.md GEMINI.md MEMORY.md GIT_WORKFLOW.md memory .memory .workflow-references .claude .codex .gemini .agents .githooks
```

Add the folder of this repository's own Git hooks if it is another one, and any file its
hooks run, such as a script in another folder.

If it prints nothing, say nothing. Otherwise read the diff and tell the user, for each file:

- **Where:** the path, the section, and the commit
  (`git log --oneline <branch>..origin/<branch> -- <path>`).
- **Effect:** what agents will do differently here, in plain words. Say so when it
  loosens a rule or runs a command on this device (a hook, a setting). One line is
  enough for memory files.

Then follow the table; this adds no approval step. After the update, re-read the
changed files, and propose a new session if an entry file changed: the loaded one
is still the old text. If git refuses because it would overwrite an ignored local
file, show both versions and ask. Never drop `--no-overwrite-ignore`: without it
the local file is replaced silently.

**Per-device check (the first git operation of a session):** Git settings and
hooks do not travel with a clone, so every device needs them once. Check silently:

- `git config --get pull.ff` prints `only`.
- The file that `git rev-parse --git-path hooks/pre-push` names exists, refuses
  to delete the main branch or drop commits from it, and names this repository's
  real default branch.
- Only if a `.gitattributes` holds `filter=lfs`: `git config --get filter.lfs.process`
  prints a value, and that hook runs `git lfs pre-push`.

If one fails, and `MEMORY.md` does not say the user declined it on this device ->
read `git-setup.md`, "Per-Device Setup".

### A.10 Undo, Recovery, and Leaked Secrets

Before undoing anything, recovering lost work, or handling a leaked secret ->
read `git-recovery.md`. In force before you have read it:

- **A leaked secret** (key, password, token): never repeat its value in chat, a
  commit message, or `MEMORY.md`. If it was pushed, stop and tell the user at
  once: revoke or replace it first.
- **Pushed commits** are never rewritten, and you never force-push on your own
  initiative.
- **Ask before any command that destroys uncommitted work:** `git reset --hard`,
  `git clean`, `git stash drop`.
- **A lost commit or branch:** run nothing else first; `git reflog` still has it.

### A.11 Review Before a Merge

Before asking the user to merge, locally or through a pull request, read
`git diff <target>...<branch>` in full and answer these in a few lines:

| Question | Report |
|----------|--------|
| Does the result match the request? | Anything missing, and anything nobody asked for |
| Why did each file change? | `git diff --stat <target>...<branch>`: one reason per file or group. A file without a reason leaves the branch |
| Was a test or check removed, skipped, or made easier to pass? | Name each one and why. A passing check proves nothing if it was changed to pass |
| Is there a risky part? | New packages, permissions, keys, automatic workflows, deletions: name each, or say none |
| What was not checked? | Say it plainly |

If the user cannot follow a part, explain it or propose a simpler version before
the merge. A review by another AI helps to find problems; the decision stays
with the user.

---

## Part B - Solo Mode

### B.1 Standard Session Workflow

1. **Verify state:** `git status`
2. **Confirm current branch:** `git branch --show-current`
3. **Update from the remote:** compare with `origin`; fast-forward if behind
   (Section A.9).
4. **New work?** Create the branch from the branch you are already working on,
   unless you explicitly want to start a fresh line from `main`:
   `git checkout -b <branch-name>`.
5. **Make changes:** write code and test.
6. **Stage:** `git add <file1> <file2>`, then read `git diff --cached`
   (Section A.8).
7. **Commit:** `git commit -m "<type>(<scope>): <short description>"`
   (Conventional Commits - see Section A.3).
8. **Backup:** propose `git push origin <branch-name>`; the user approves.

### B.2 Merging in Solo Mode

- Direct merge into `main` is acceptable in Solo mode. There is nobody to
  review you, so the review pressure becomes: **run the code locally before
  merging.** Merging into `main` still triggers the single confirmation prompt
  defined in Part E (E.6). Update `main` from the remote first (A.9); that
  fast-forward needs no confirmation.
- Before asking for the merge, give the review (A.11).
- Prefer `git merge --no-ff <branch>` so each merged branch leaves a visible
  bubble in history. This makes future archaeology easier than fast-forward
  merges. A pull request uses a merge commit too.
- **Branch holds "wip" commits** -> before the first push, propose combining them: `git reset --soft $(git merge-base main HEAD)`, then commit again in clear steps. Once pushed, leave them: tidying would need a forced push.
- **Right after the merge** -> run `git diff --quiet HEAD^2 HEAD`. Exit 0: the files equal the branch already tested. Exit 1: `main` had moved, and two changes can break each other without a conflict -- run the checks again before proposing the push. If they fail, fix it or undo the merge (A.10) first.
- After merge, propose pushing `main`; once it is pushed, delete the merged local
  branch (Section A.7.2).

### B.3 What Solo Mode Deliberately Skips

- Mandatory PR + reviewer (no second pair of eyes available).
- Required CI checks (encouraged but not gated).

**However:** if a Solo project graduates to Team mode (a second contributor
joins, or it becomes a public repo), Part C must be turned on **before** the
new contributor's first commit lands.

### B.4 Minimum Protection for `main`

When a remote is first connected, the repository becomes public, or a second
person joins -> read `git-setup.md`, "Protecting `main`".

---

[A2 >= B OR B6 >= B ONLY]:

---

## Part C - Team Mode

Team mode adds review, branch protection, and CI on top of the Shared
Core. Its full template lives in `git-workflow-team.md` -- read that file
when the project is Team mode, or when a Solo project graduates by adding
a second contributor (see B.3). Generate Part C into the same
`.workflow-references/GIT_WORKFLOW.md` file, directly after Part B.
