---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and the work is ready to merge into its base branch and push
---

# Finishing a Development Branch

## Overview

**Core principle:** Verify tests → detect the branch → merge the feature branch into its base branch → test the merged result → delete the feature branch → push the base branch → report.

**Announce at start:** "I'm using the finishing-a-development-branch skill to complete this work."

## Step 1: Verify Tests

Run the project's full test suite (`npm test` / `cargo test` / `pytest` / `go test ./...`).

**If tests fail**, report the failures and stop:

```
Tests failing (<N> failures). Must fix before completing:

[Show failures]
```

**If tests pass:** continue to Step 2.

## Step 2: Detect the Current Branch

```bash
BRANCH=$(git branch --show-current)
DEFAULT_BRANCH=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')
DEFAULT_BRANCH=${DEFAULT_BRANCH:-main}
git status --short
```

| State | Default action | Cleanup |
|-------|----------------|---------|
| Integration branch (`BRANCH` == base) | Commit dirty work, test, push | None; never merge or delete this branch |
| Feature branch (`BRANCH` != base) | Merge into the base, test, delete, push | Delete after a local merge |
| Detached HEAD | Create the named branch, then feature-branch flow; otherwise stop and report | None |

Do not create a worktree at this stage. If the harness already placed you in one, use it as the current checkout and finish there.

## Step 3: Determine the Base Branch

The base is also the integration branch. Use the plan's `**Base:**` field. Default to `main`; this fork uses `personal` because `main` mirrors upstream. If there is no plan, use the repository's documented integration branch. If the base is genuinely ambiguous, stop and ask before merging: merging into the wrong base is expensive to undo.

## Step 4: Integrate by Default

Do not present an integration menu. The default is merge, test, delete, push.

If `BRANCH` equals the base, use the integration-branch path: never merge it into itself and never delete it. Otherwise use the feature-branch path.

### Feature branch

```bash
git switch <base-branch>
git pull
git merge <feature-branch>
<test command>
git branch -d <feature-branch>
git push origin <base-branch>
```

If the base has no upstream, continue without the pull and say so in the report.

### Integration branch, committed

```bash
<test command>
git push
```

A red suite here is a stop — do not push.

### Integration branch, dirty

```bash
git add -A
git commit -m "<message>"
<test command>
git push
```

A red suite here is a stop — do not push.

### Detached HEAD

Stop and report. If the plan or your human partner supplied a branch name, create it from `HEAD` and follow the feature-branch flow.

### Failures are stops

- If the full suite fails before the merge, stop and report.
- If the merge conflicts, resolve only when the intent is unambiguous from the spec and plan; otherwise stop and leave the branch in place.
- If the suite fails on the merged result, stop, leave the branch in place, and do not push.
- If the push is rejected, investigate; do not force-push unless your human partner explicitly asks.

### Explicit-request alternatives

A pull request, keeping the branch, or discarding work happens only when your human partner explicitly asks for it. Do not offer these options.

- **Pull request:** push the feature branch and create the pull/merge request with the forge's tooling, following the repository's PR template.
- **Keep as-is:** report "Keeping `<branch>` as-is." Do not delete anything.
- **Discard:** confirm first with the exact typed word:

```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>

Type 'discard' to confirm.
```

Wait for that exact confirmation, then:

```bash
git branch -D <branch>
```

## Step 5: Report

Report the base branch, the test result, what was merged and pushed, and whether the feature branch was deleted. If the work is still unmerged, say where it lives.

## Quick Reference

| State | Default |
|-------|---------|
| Feature branch | Merge into base, test, delete, push |
| Integration branch, dirty | Commit, test, push |
| Integration branch, committed | Test, push |
| Detached HEAD | Stop and report unless a branch name is known |
| Explicit request: PR | Push branch, create PR |
| Explicit request: keep | Report; delete nothing |
| Explicit request: discard | Typed `discard`, then force-delete |

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Tests passed earlier this session" | Run the suite on the tree you are about to integrate. A green run only proves the tree it ran on. |
| "Tests failed, but the push is harmless" | A red merged suite is never pushed. Leave the branch in place and report. |
| "I should offer merge/PR/keep just in case" | Integration defaults to merge and push. PR, keep, and discard are explicit requests. |
| "The plan is small, merge it on main directly" | Plan work runs on a feature branch and merges back. |
| "The base is obviously main" | Use the plan's `**Base:**`. This fork uses `personal`; a wrong base is expensive to undo. |
| "The branch is merged, so I can also clean up a worktree" | Leave worktrees alone. The harness owns them. |
| "The push was rejected — force-push will fix it" | A rejected push means the remote moved. Investigate; force-push only on an explicit request. |
| "'Yeah, get rid of it' counts as confirmation" | Only the typed word `discard` authorizes deletion. |
