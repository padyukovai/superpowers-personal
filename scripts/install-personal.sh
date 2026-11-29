#!/usr/bin/env bash
#
# Install this personal fork as a Cursor local plugin.
#
# Cursor only loads real directories from ~/.cursor/plugins/local; a symlink
# pointing outside that directory is skipped. This script therefore syncs the
# working tree into the local plugin directory instead of linking it.
#
# Usage:
#   scripts/install-personal.sh
#   CURSOR_PLUGIN_DIR=/some/other/dir scripts/install-personal.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEST="${CURSOR_PLUGIN_DIR:-$HOME/.cursor/plugins/local/superpowers-personal}"

if [[ ! -f "$REPO_ROOT/.cursor-plugin/plugin.json" ]]; then
  echo "error: .cursor-plugin/plugin.json not found in $REPO_ROOT" >&2
  exit 1
fi

if ! command -v rsync >/dev/null 2>&1; then
  echo "error: rsync is required" >&2
  exit 1
fi

mkdir -p "$DEST"
rsync -a --delete \
  --exclude '.git/' \
  --exclude 'node_modules/' \
  "$REPO_ROOT/" "$DEST/"

echo "Cursor plugin synced to $DEST"

if [[ -d "$HOME/.cursor/plugins/local/superpowers" ]]; then
  echo "warning: $HOME/.cursor/plugins/local/superpowers still exists." >&2
  echo "         Cursor loads both copies when plugin names differ, so remove or move the old directory." >&2
fi

cat <<EOF

OpenCode / bb:
  Add this directory to the "plugins" array in ~/.config/opencode/opencode.jsonc:
    "plugins": ["$REPO_ROOT"]

  No copy is needed there: OpenCode loads the package directly from the repo.
EOF
