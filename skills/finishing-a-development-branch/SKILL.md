---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work
---

# Finishing a Development Branch

## Overview

**Core principle:** Verify tests → detect the current branch → present options → execute the choice → report.

**Announce at start:** "I'm using the finishing-a-development-branch skill to complete this work."

## Step 1: Verify Tests

Run the project's full test suite (`npm test` / `cargo test` / `pytest` / `go test ./...`).

**If tests fail**, report the failures and stop — the menu comes after a green suite:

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

| State | Menu | Cleanup |
|-------|------|---------|
| Feature branch | Standard 3 options | Delete the branch after a local merge |
| Default branch (`main`/`master`) | Commit/push, move to a branch, or keep | None |
| Detached HEAD | Push as a new branch, or keep | None |

Do not create a worktree at this stage. If the harness already placed you in one, use it as the current checkout and finish there.

## Step 3: Determine the Base Branch

Only needed on a feature branch. The base is whatever this work forked from — usually named in the plan, the conversation, or the branch's upstream. If it is not already known, ask: "This branch split from <your best guess> - is that correct?" Confirm before merging: merging into the wrong base is expensive to undo.

## Step 4: Present Options

**Feature branch — present exactly these 3 options:**

```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (I'll handle it later)

Which option?
```

**Default branch — if there are uncommitted changes, present these 3 options:**

```
Implementation complete on <branch>. What would you like to do?

1. Commit and push to <branch>
2. Move the work to a feature branch and create a Pull Request
3. Keep the changes as-is

Which option?
```

**Default branch — if the work is already committed, present these 2 options:**

```
Implementation complete on <branch>. What would you like to do?

1. Push <branch>
2. Keep it as-is

Which option?
```

**Detached HEAD — present exactly these 2 options:**

```
Implementation complete. You're on a detached HEAD.

1. Push as a new branch and create a Pull Request
2. Keep as-is

Which option?
```

Present the menu exactly as written. Wait for the answer; the integration decision is your human partner's.

## Step 5: Execute the Choice

### Merge Locally

```bash
git switch <base-branch>
git pull
git merge <feature-branch>
<test command>
```

If tests fail on the merged result: stop, leave the branch in place, and investigate — nothing has been pushed, so the merge is local and recoverable.

Once the merged result is green, delete the feature branch:

```bash
git branch -d <feature-branch>
```

### Push and Create a PR

```bash
git push -u origin <branch>
# From a detached HEAD, name the new branch on the remote:
# git push origin HEAD:refs/heads/<new-branch>
```

Then create the pull/merge request against <base-branch> with the forge's tooling — its CLI if one is available, or the creation URL most forges print when you push — following the repo's PR template and conventions if present, and report the URL to your human partner.

### Commit and Push on the Default Branch

```bash
git add -A
git commit -m "<message>"
git push
```

### Move Work to a Feature Branch

```bash
git switch -c <type>/<short-name>
git add -A
git commit -m "<message>"
git push -u origin <branch>
```

Then create the pull request as above.

### Keep As-Is

Report: "Keeping <branch> as-is." Do not delete anything.

### If your human partner asks to discard the work

This path exists only as a response to an explicit request to throw the work away. Confirm first:

```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>

Type 'discard' to confirm.
```

Wait for that exact confirmation. When it arrives:

```bash
git branch -D <branch>
```

## Step 6: Report

Report the final branch, the test result, and what was pushed or merged. If the work is still unmerged, say where it lives.

## Quick Reference

| State | Options | Branch cleanup |
|-------|---------|----------------|
| Feature branch | Merge locally / PR / keep | Delete after a local merge |
| Default branch, dirty | Commit and push / move to branch / keep | None |
| Default branch, committed | Push / keep | None |
| Detached HEAD | Push as new branch / keep | None |
| Discard (explicit request only) | Force-delete the branch | Yes |

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Tests passed earlier this session" | Run the suite on the tree you are about to integrate. A green run only proves the tree it ran on. |
| "They obviously want it merged" | Integration is your human partner's decision. Present the menu and wait. |
| "They seem done with this feature — I'll offer to discard it" | The menu is complete as written. Discard happens only when your human partner asks for it in so many words. |
| "'Yeah, get rid of it' counts as confirmation" | Only the typed word `discard` authorizes deletion. |
| "This is a big change, so I should create a worktree now" | Worktree creation is not part of finishing. Use the current checkout. |
| "The branch is merged, so I can also clean up a worktree" | Leave worktrees alone. The harness owns them. |
| "The base branch is obviously main" | Confirm the fork point or ask. Merging into the wrong base is expensive to undo. |
| "The push was rejected — force-push will fix it" | A rejected push means the remote moved. Investigate; force-push only on your human partner's explicit request. |
