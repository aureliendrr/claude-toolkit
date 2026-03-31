#!/bin/bash
# Block: force push (any branch) + push/commit/merge/rebase/reset on main/master
# Triggered only on: Bash(git *)
set -euo pipefail

COMMAND=$(jq -r '.tool_input.command // ""')
CMD=$(echo "$COMMAND" | tr '[:upper:]' '[:lower:]' | tr -s ' ')

# --- Force push (any branch) ---
if echo "$CMD" | grep -qE '\bgit\s+push\b.*(\s--force\b|\s-f\b)'; then
  echo "BLOCKED: git push --force is prohibited" >&2
  echo "Use git pull --rebase to synchronize instead" >&2
  exit 2
fi

# If command creates a branch first (checkout -b / switch -c), allow
echo "$CMD" | grep -qE '\bgit\s+(checkout\s+-b|switch\s+-c)\b' && exit 0

# --- Dangerous ops on main/master ---
if echo "$CMD" | grep -qE '\bgit\s+(push|commit|merge|rebase|reset)\b'; then
  PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
  BRANCH=$(git -C "$PROJECT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
  if [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
    echo "BLOCKED: git operation on protected branch '$BRANCH' is prohibited" >&2
    echo "Create a feature branch and open a PR instead" >&2
    exit 2
  fi
fi

exit 0
