---
description: "Open a draft pull request for the current, already pushed branch."
argument-hint: "[base branch]"
---

Open a draft pull request for the current branch.

## 1. Detect Branch State

- Base: the argument, else the integration branch (the project `./CLAUDE.md` names it; else see `/tt:act:branch` §3). `git branch --show-current` — abort if on the base.
- The branch must be on the remote with nothing local left to push: `git rev-parse --abbrev-ref @{upstream}` resolves and `git log @{upstream}..HEAD` is empty. Otherwise print the push command for the user (`git -C <repo> push -u origin <branch>`) and stop.
- The branch must be ahead of its base: `git log <base>..HEAD` is not empty.
- `gh pr view --json url,state 2>/dev/null` — if a PR already exists, report its URL and stop.

## 2. Generate PR Body

Sources:
1. **Plan file**, only when its slug matches the branch (`feat/2026-05-16-add-foo` → `docs/plans/2026-05-16-add-foo.md`): Goal and a link.
2. **Commits on the branch** (`git log --oneline <base>..HEAD`).

Structure, when the repository has no `.github/PULL_REQUEST_TEMPLATE.md` (else follow the template):
```markdown
## Goal
<one sentence: what this changes for a user or caller>

## Changes
<a handful of bullets, by capability, not by commit>

## Verification
<only checks that ran: the tests, a run, or a measurement with its numbers; `Not verified` when none ran>

## Plan
See [docs/plans/<filename>.md](<relative-link>).   <!-- only when a plan exists -->
```

## 3. Title

- If the branch name follows `<type>/<date>-<slug>`, derive a title like `<Type>: <slug humanised>` (e.g. `feat/2026-05-16-add-foo` → `feat: add foo`).
- If the plan's Goal line is concise, use it.
- Otherwise write a short title from the commits, in the style of the repository's recent PR titles.
- In every case: when the branch name or the commits name an issue id, put it in the title, where the repository's recent PR titles put it, else first.

## 4. Open the PR

Pass the body on stdin:

```bash
gh pr create --draft --title "<title>" --body-file - <<'EOF'
<body>
EOF
```

Pass `--base <base>` if the base is not the repo default.

If `gh` is unavailable, print the title, body, and the URL that would open the web form (`https://github.com/<owner>/<repo>/compare/<branch>?expand=1`), and ask the user to open it manually.

## 5. Report
The PR URL. The user marks it ready (`gh pr ready`) when the work is done.
