---
name: git-workflow
description: Use when starting implementation work or deciding where to work - keeps work in the current checkout, uses the current branch for small changes and a feature branch for large ones, and creates a git worktree only when the human partner explicitly asks
---

# Git Workflow

## Overview

Work in the checkout you are already in. Do not create a worktree on your own.

**Core principle:** Small change → current branch. Large change → feature branch. Worktree → only on an explicit request.

**Announce at start:** "I'm using the git-workflow skill to choose where to work."

## Step 1: Inspect the Current State

```bash
git rev-parse --show-toplevel
git branch --show-current
git status --short
```

- If you are already inside a linked worktree created by the harness (for example, a bb environment), stay there. It is your workspace; do not create another one.
- If `git branch --show-current` is empty and the harness did not deliberately put you in a detached HEAD, create a branch before committing.

## Step 2: Choose the Workspace

| Situation | Action |
|-----------|--------|
| Small change: one file, a small fix, docs or config, no new subsystem | Work on the current branch, including `main`. |
| Large change: multi-step plan, several files, a new feature or subsystem, a risky refactor | Create a feature branch. |
| Not sure which one it is | Prefer a feature branch. |
| Your human partner explicitly asks for a worktree | Create one (see "Explicit Worktree Request"). |
| Already in a linked worktree | Stay there; do not create another. |

A branch is enough. Do not use a worktree just to get isolation from another branch.

## Step 3: Create a Feature Branch

```bash
git switch -c <type>/<short-name>
```

Use the repository's existing branch naming when it has one. Do not push or open a pull request yet.

## Step 4: Check the Baseline

Run the project's setup if dependencies are missing, then run the test suite once so you know the starting state. If tests fail, report the failures before implementation; proceeding is your human partner's call.

## Explicit Worktree Request

Only when your human partner says "worktree" or otherwise asks for one:

- Prefer a native worktree tool if the harness provides one.
- Otherwise use `git worktree add <path> -b <branch>`.
- Put project-local worktrees under `.worktrees/` and verify that directory is git-ignored.
- Report the worktree path and branch.

Do not offer a worktree as a normal option, and do not create one because a plan is large or because the change feels risky.

## Quick Reference

| Situation | Action |
|-----------|--------|
| Small change | Current branch, including `main` |
| Large change | Feature branch |
| Unsure | Feature branch |
| Already in a linked worktree | Stay; do not create another |
| User explicitly asks for a worktree | Native tool, or `git worktree add` |
| Detached HEAD without a harness reason | Create a branch before committing |

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "A worktree is safer" | A branch gives the same isolation without a second checkout. Use a worktree only when asked. |
| "The plan is big, so I need a worktree" | Big means a feature branch. |
| "I'm already in a worktree, so I should make another" | No. The existing worktree is your workspace. |
| "Main is fine for this large change" | Large changes go on a feature branch. |
| "The user didn't say no to a worktree" | Silence is not a request. |
| "I'll work on main because it is faster" | Small changes may use main. Large ones get a branch. |
