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
  Work happens in the current checkout: small changes may stay on the current
  branch (including `main`), large changes get a feature branch, and a worktree
  is created only when the user explicitly asks for one.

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
