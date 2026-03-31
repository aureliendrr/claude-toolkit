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

link_dir_contents() {
  local src_dir="$1"
  local dst_dir="$2"
  local label="$3"

  echo ""
  echo "[$label]"
  if [ -d "$src_dir" ] && [ "$(ls -A "$src_dir" | grep -v .gitkeep)" ]; then
    mkdir -p "$dst_dir"
    for file in "$src_dir"/*; do
      [ -f "$file" ] || continue
      name="$(basename "$file")"
      [ "$name" = ".gitkeep" ] && continue
      backup_and_link "$file" "$dst_dir/$name"
    done
  else
    echo "  (empty — add files and re-run)"
  fi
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
for hook in "$TOOLKIT_DIR/hooks"/*.sh; do
  [ -f "$hook" ] || continue
  name="$(basename "$hook")"
  backup_and_link "$hook" "$CLAUDE_DIR/hooks/$name"
done

# Commands
link_dir_contents "$TOOLKIT_DIR/commands" "$CLAUDE_DIR/commands" "commands"

# Skills (each skill is a directory with SKILL.md inside)
echo ""
echo "[skills]"
mkdir -p "$CLAUDE_DIR/skills"
has_skills=false
for skill_dir in "$TOOLKIT_DIR/skills"/*/; do
  [ -d "$skill_dir" ] || continue
  name="$(basename "$skill_dir")"
  backup_and_link "$skill_dir" "$CLAUDE_DIR/skills/$name"
  has_skills=true
done
if [ "$has_skills" = false ]; then
  echo "  (empty — add skill directories and re-run)"
fi

echo ""
echo "Done! Restart Claude Code for changes to take effect."
