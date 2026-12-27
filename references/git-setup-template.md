---
id: git-setup-template
scope: "git-setup.md template: new-repository files, per-device settings and hooks, protection for the main branch"
read-when: "Phase 4 plan document generation, Category B git workflow"
depends-on: [git-workflow-template]
priority: P1
tags: [templates, type-b, git-workflow, generation]
---

#### `.workflow-references/git-setup.md` - Repository, Device & Branch Setup

> Always generated, as a companion of `GIT_WORKFLOW.md`. Adapt the `.gitignore`
> rules to the tech stack from A1. Add the frontmatter every companion carries
> (`id: git-setup`).

````markdown
# Git Setup

Read when a repository is new or lacks one of these files, when the per-device
check (`GIT_WORKFLOW.md` A.9) fails, and when `main` needs protection. The git
boundary holds here too: each fix is proposed, then done on approval.

## A.1 Repository Initialization

Every new repo starts with at least these files:

```
+-- README.md          # Project overview and quick-start
+-- .gitignore         # Ignore rules (generate via gitignore.io)
+-- .gitattributes     # Line endings: text is LF everywhere
+-- LICENSE            # Open-source license if applicable
```

[A2 >= B ONLY]:

For Team mode, add:

```
+-- CONTRIBUTING.md                       # How collaborators participate
+-- .github/
    +-- PULL_REQUEST_TEMPLATE.md          # PR template
    +-- ISSUE_TEMPLATE/                   # Issue templates
```

**`.gitignore` rules:**
- <Derived from A1: tech-stack-specific ignore patterns (Python, Node, Go, etc.)>
- **Agent workflow files:** track `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `MEMORY.md`
  and `.workflow-references/` by default, so every device and teammate works from
  the same rules. Ignore one only when the user asks. If `.gitignore` already
  lists them, say so and propose removing the lines. In a public repository
  everyone can read them: name the files and ask before their first commit.
- **Agent temp files:** ignore the temp directory used for scratch work
  (default `.tmp/`) so nothing a clear pass (`GIT_WORKFLOW.md` A.8) would delete can ever be
  committed.
- **Security (universal):** never commit secret files such as `.env`, API keys,
  signed certs, or local credential dumps. If one was
  committed, follow `git-recovery.md`.
- **Secret names:** keep each secret's *name* in the repository and its value
  outside: commit `.env.example` with empty values, ignore `.env`.
- **Lock files:** commit the lock file (exact package versions): it is generated,
  but it makes the next build match this one.
- Create the `.gitignore` **before the first commit** so secrets cannot leak
  into history.

**`.gitattributes` rules:**

**If the repository has no `.gitattributes`** -> create it in the project root
**before the first commit**, together with `.gitignore`:

```
# Text is LF in every checkout, Windows included; binary files stay untouched.
* text=auto eol=lf
```

- **Why:** without it, line endings depend on each person's `core.autocrlf`,
  which no clone carries. On Windows a checkout can turn text into CRLF, which
  breaks shell scripts on Linux, changes file hashes and fills diffs with noise.
- **If the repository tracks `.bat` or `.cmd` files** -> add `*.bat text eol=crlf`
  and `*.cmd text eol=crlf` below that line; later lines win.
- **If a `.gitattributes` exists without that line** -> add the line at the top and
  keep the others (Git LFS writes some).
- **Check after `git add`:** `git ls-files --eol` shows no `i/crlf` and no `i/mixed`.
- **If the repository already has commits** -> propose it as a commit of its own:
  add the file, run `git add --renormalize .`, commit. A checkout made earlier
  keeps its old endings until git writes each file again; with nothing
  uncommitted, and on the user's yes, `git rm -r --cached -q .` and then
  `git reset --hard` do that.

## Per-Device Setup

**Per-device check (the first git operation of a session):** Git settings and hooks do not
travel with a clone, so every device needs them once. Run the checks silently
and report what is missing in one message. Each fix changes the user's device:
name it and act on approval. If the user declines one, record it in `MEMORY.md`
with a neutral label, such as "the Windows laptop", and do not ask again on that device.
Never write the computer's own name: it can contain a person's name.

| Check | Good | Otherwise propose |
|-------|------|-------------------|
| `git config --get pull.ff` | `only` | `git config --global pull.ff only`, so a manual `git pull` on a diverged branch refuses instead of creating a merge commit. If `git config --show-scope --get pull.ff` says `local`, this repository overrides it: `git config pull.ff only` here |
| Read the file that `git rev-parse --git-path hooks/pre-push` names | It refuses to delete the main branch or drop commits from it, and names this repository's real default branch | Installing the guard, below |
| Only if a `.gitattributes` holds `filter=lfs`: `git lfs version` and `git config --get filter.lfs.process` | Both print a value, and the `pre-push` file runs `git lfs pre-push` | Installing Git LFS, then `git lfs install --skip-repo`, which sets the filters and leaves hooks alone; never `git lfs install --force`, which overwrites the guard |

**Installing the guard.** Where it goes depends on `git config --show-scope --get core.hooksPath`:

- **`global`** -> that folder; it then covers every repository on the device.
- **Empty** -> the user chooses: `.git/hooks/pre-push`, for this repository only;
  or a personal folder for all (`~/.git-hooks`, then
  `git config --global core.hooksPath ~/.git-hooks`). Say first that a personal
  folder stops the hooks inside every repository's own `.git/hooks`.
- **`local`** -> the project has its own folder, which replaces the personal one:
  propose adding the guard there.
- **A `pre-push` already exists** -> never overwrite it: show it and propose one
  file that does both. The standard Git LFS hook can be replaced, because the
  guard hands over to LFS.

```sh
#!/bin/sh
# Refuses to delete the main branch or to drop commits from it. Other pushes pass.
refs=$(cat)
while read -r _ new ref old; do
  case $ref in refs/heads/main|refs/heads/master) ;; *) continue ;; esac
  name=${ref#refs/heads/}
  case $new in *[!0]*) ;; *) echo "BLOCKED: this push would delete $name" >&2; exit 1 ;; esac
  case $old in *[!0]*) ;; *) continue ;; esac
  git cat-file -e "$old^{commit}" 2>/dev/null || {
    echo "BLOCKED: the server's $name has commits you have not seen; run git fetch" >&2; exit 1; }
  git merge-base --is-ancestor "$old" "$new" || {
    echo "BLOCKED: this push would remove these commits from $name:" >&2
    git --no-pager log --oneline -n 20 "$new..$old" >&2; exit 1; }
done <<REFS
$refs
REFS
# Git LFS uploads through a hook of this name, so hand over where it is used.
if git grep -q 'filter=lfs' HEAD -- .gitattributes '*/.gitattributes' 2>/dev/null; then
  printf '%s\n' "$refs" | git lfs pre-push "$@" || exit 1
fi
```

If the default branch has another name, add it to the first `case` line. Make the
file executable (`chmod +x`), then test it without a push; this must print
`BLOCKED`:

```
printf '(delete) %040d refs/heads/main %040d\n' 0 1 | sh "$(git rev-parse --git-path hooks/pre-push)" origin -
```

## Protecting `main`

When a remote is first connected, or the repository becomes public:

| Condition | Action |
|-----------|--------|
| Public repository, or a paid GitHub plan | Propose a ruleset the user creates: **Settings -> Rules -> Rulesets**, target the default branch, enforcement Active, only **Restrict deletions** and **Block force pushes**. No required approval: GitHub does not let authors approve their own pull request |
| Private repository on GitHub Free | Rulesets are not available. Say so once and propose three guards: a `pre-push` hook on each device that refuses to delete `main` or drop commits from it and lets every other push pass; a second full copy; an agent that pushes only on approval |
| A `pre-push` hook is the guard | Per-Device Setup, above, installs and tests it. A clone does not copy hooks, so each device needs it |
| A second person joins a private repository | Hooks no longer cover every machine: recommend a paid plan with a server rule |
````
