---
id: git-recovery-template
scope: "git-recovery.md template: undo, recovery of lost work, leaked secrets, the one forced push"
read-when: "Phase 4 plan document generation, Category B git workflow"
depends-on: [git-workflow-template]
priority: P1
tags: [templates, type-b, git-workflow, generation]
---

#### `.workflow-references/git-recovery.md` - Undo, Recovery & Leaked Secrets

> Always generated, as a companion of `GIT_WORKFLOW.md`. Add the frontmatter
> every companion carries (`id: git-recovery`).

````markdown
# Undo, Recovery, and Leaked Secrets

Two questions choose the undo: where is the mistake, and has it been pushed?

| Where the mistake is | Action |
|----------------------|--------|
| Edited, not committed | `git restore <path>`. Git cannot bring the edit back, so ask first, unless every change in the file is this run's own |
| Committed, not pushed | `git commit --amend`, or `git reset --soft HEAD~1` to take the commit apart; both keep the work |
| Pushed | `git revert <sha>`: a new commit with the opposite change. Never rewrite pushed commits |
| A whole merge, not pushed | `git reset --merge HEAD^`, right after the merge: the branch keeps the work, and unsaved edits stay |
| A whole merge, pushed | `git revert -m 1 <merge-sha>`. Merging the same branch again brings nothing back; to get the work back later, revert the revert |
| A tracked file should be ignored | `.gitignore` alone changes nothing for it. Propose `git rm --cached <path>` plus the ignore line: the file stays on this disk, but the next update deletes it from every other clone, so warn their users first |
| A rebase went wrong, a commit is lost, or a branch was deleted | Run nothing else first. Find the commit in `git reflog`, then `git branch <name> <sha>` |

**Ask before any command that destroys uncommitted work:** `git reset --hard`,
`git clean`, `git stash drop`. Show `git status --short` first, and propose a
commit: committed work can be recovered, uncommitted work usually cannot. Before
`git clean`, also show `git clean -n` with the same options: `git status` hides
ignored files, and `-x` deletes them, a local `.env` included.

**A leaked secret** (key, password, token). Never repeat its value in chat, a
commit message, or `MEMORY.md`.

| State | Action |
|-------|--------|
| Committed, not pushed | Take it out of every commit before any push (`git reset --soft` to the commit before it, unstage it, commit again), add the file to `.gitignore`, and tell the user |
| Pushed | Stop and tell the user at once: **revoke or replace the secret first**. Assume it was copied; deleting the line leaves it in history. Then the user checks whether it was used, and the file is removed in a new commit. Rewriting history needs a forced push and seldom helps once the secret is dead -- the user decides |
| Something that cannot be cancelled was pushed, such as personal data | Stop and tell the user at once. Here rewriting history can be worth its cost: say that it needs a forced push, and that clones, forks and cached pages keep the old copy. The user decides and runs it |

**The one case for a forced push** is that last row, once the user has decided.
The agent prepares each step; the user runs the push:

1. `git fetch origin`, then show what the push removes:
   `git log --oneline <branch>..origin/<branch>`. Note `<sha>`, the output of
   `git rev-parse origin/<branch>`.
2. Back up outside the repository: `git bundle create <path> --all`. It holds the
   private data too, so the user deletes it once the result is confirmed.
3. If a ruleset blocks forced pushes, the user switches it off for this push.
4. `git push --force-with-lease=<branch>:<sha> origin <branch>`, which refuses if
   the server moved after step 1. Add `--no-verify` only if a `pre-push` hook
   refuses it. That skips the whole hook: with Git LFS, run
   `git lfs push origin <branch>` first.
5. Switch the ruleset on again, and replace every other clone with a fresh one;
   an old clone can push the data back.
````
