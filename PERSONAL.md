# Personal fork workflow

This repository is a personal fork of
[obra/superpowers](https://github.com/obra/superpowers). It is the single source
of truth for the customized workflow.

## Remotes and branches

```text
origin   git@github.com:padyukovai/superpowers-personal.git
upstream https://github.com/obra/superpowers.git

main     mirror of upstream/main, never edited locally
personal working branch with personal changes, pushed to origin/personal
```

Keep one commit per customized skill so upstream updates are easy to review.

## Updating from upstream

```bash
git fetch upstream
git switch personal
git rebase upstream/main
```

Resolve conflicts only in the files changed on the `personal` branch. Enable
`git config rerere.enabled true` once to reuse conflict resolutions.

Push the rebased branch with `git push --force-with-lease origin personal`.

## Install for Cursor

Cursor loads real directories from `~/.cursor/plugins/local`; it does not follow
symlinks that point outside that directory.

```bash
scripts/install-personal.sh
```

Then reload Cursor. The plugin manifest is named `superpowers-personal` so it
cannot silently replace or merge with the official `superpowers` marketplace
plugin. Disable or uninstall the official plugin before using the fork, because
Cursor loads both when they have different names and their skill names overlap.

## Install for OpenCode and bb

OpenCode loads the package directly; no copy is needed. Add the repository to the
global config at `~/.config/opencode/opencode.jsonc`:

```jsonc
{
  "plugins": ["/home/tuhlom/Projects/superpowers-personal"]
}
```

bb provider-backed threads use the same OpenCode config, so they inherit the
plugin. Restart or reload the OpenCode service after changing the config.

## Personal customizations

- `skills/using-git-worktrees/` was replaced by `skills/git-workflow/`.
  Work happens in the current checkout: plan work always gets a feature
  branch, small ad-hoc changes may stay on the current branch (`personal`
  here), and `main` is never edited locally. A worktree is created only when
  the user explicitly asks for one.

## Personal workflow

Feature work follows this default:

1. Brainstorming keeps its questions and approach selection.
2. The agent writes the design doc and the implementation plan in one pass.
3. The agent presents a short combined summary and asks for one approval or
   correction covering both documents.
4. After approval, the agent gives one start line and asks you to compact
   the chat. Send that line after compacting; implementation starts then.
5. Execution is native (`executing-plans`) on a feature branch, using the
   plan's `Branch`, `Base`, and `Stages`.
6. A fresh subagent reviews each stage; Critical/Important findings get one
   fix pass, and Minor findings go to the ledger.
7. For a multi-stage plan, the final whole-branch review runs; a one-stage
   plan uses its stage review as the final review. Then
   `finishing-a-development-branch` merges into the base branch, tests the
   merged result, deletes the feature branch, and pushes the base branch.
8. `subagent-driven-development` is available only on explicit request.

The default base is `main`. In this fork the base is `personal`, because
`main` mirrors upstream. A pull request, keeping a branch, or discarding work
happen only on explicit request.

## Where to customize

- `skills/using-superpowers/SKILL.md` — the bootstrap and routing rules injected
  at session start.
- `skills/<name>/SKILL.md` — the individual workflow skills.
- `skills/<name>/references/` and `*.md` — supporting material loaded on demand.

Skill names must stay stable: other skills and the harness bootstrap refer to
them by name. Change the behavior inside a skill instead of renaming it.

## Upstream compatibility

This fork is not intended for upstream pull requests. Do not send personal
changes to `obra/superpowers`.
