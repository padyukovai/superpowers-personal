# Editing this fork from bb

This repository is the source of truth for the personal Superpowers workflow.

- Edit skills and manifests only here, never in
  `~/.cursor/plugins/local/superpowers-personal` (that directory is generated).
- After changing anything under `skills/` or `.cursor-plugin/`, run
  `scripts/install-personal.sh` to refresh the Cursor copy.
- OpenCode and bb read this repository directly through the `plugins` entry in
  `~/.config/opencode/opencode.jsonc`; no copy or sync is needed for them.
- Keep `main` as a clean mirror of `upstream/main`. Put personal changes on the
  `personal` branch.
- Do not send fork-specific changes to `obra/superpowers`.
