#!/usr/bin/env bash
# Install claude-toolkit: creates symlinks from ~/.claude/ to this repo.
# Safe to re-run — backs up existing files before replacing.

set -euo pipefail

TOOLKIT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

backup_and_link() {
  local source="$1"
  local target="$2"

  if [ -L "$target" ]; then
    echo "  ↻ $target (already a symlink, updating)"
    rm "$target"
  elif [ -e "$target" ]; then
    echo "  ⚠ $target exists, backing up to ${target}.bak"
    mv "$target" "${target}.bak"
  fi

  ln -s "$source" "$target"
  echo "  ✓ $target → $source"
}

echo "Installing claude-toolkit..."
echo ""

# Ensure ~/.claude exists
mkdir -p "$CLAUDE_DIR"

# Settings
echo "[settings]"
backup_and_link "$TOOLKIT_DIR/settings.json" "$CLAUDE_DIR/settings.json"

# Instructions
echo ""
echo "[instructions]"
backup_and_link "$TOOLKIT_DIR/instructions/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
backup_and_link "$TOOLKIT_DIR/instructions/RTK.md" "$CLAUDE_DIR/RTK.md"

# Hooks
echo ""
echo "[hooks]"
mkdir -p "$CLAUDE_DIR/hooks"
backup_and_link "$TOOLKIT_DIR/hooks/rtk-rewrite.sh" "$CLAUDE_DIR/hooks/rtk-rewrite.sh"

# Skills (link the whole directory)
echo ""
echo "[skills]"
if [ -d "$TOOLKIT_DIR/skills" ] && [ "$(ls -A "$TOOLKIT_DIR/skills" | grep -v .gitkeep)" ]; then
  # Link individual skill files (not the directory, to not break other things in ~/.claude/)
  for skill in "$TOOLKIT_DIR/skills"/*.md; do
    [ -f "$skill" ] || continue
    name="$(basename "$skill")"
    mkdir -p "$CLAUDE_DIR/skills"
    backup_and_link "$skill" "$CLAUDE_DIR/skills/$name"
  done
else
  echo "  (no skills yet — add .md files to skills/ and re-run)"
fi

echo ""
echo "Done! Restart Claude Code for changes to take effect."
