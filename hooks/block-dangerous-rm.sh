#!/bin/bash
# Block dangerous rm commands (rm -rf /, rm -rf *, rm -rf ~, etc.)
# Triggered only on: Bash(rm *)
set -euo pipefail

COMMAND=$(jq -r '.tool_input.command // ""')
CMD=$(echo "$COMMAND" | tr '[:upper:]' '[:lower:]' | tr -s ' ')

# Need recursive flag (-r, -rf, -fr, --recursive)
echo "$CMD" | grep -qE '\brm\s+(-[a-z]*r|--recursive)' || exit 0

# Extract paths after rm + flags
PATHS=$(echo "$CMD" | sed -E 's/.*\brm\s+(-[a-zA-Z]+\s+)*//')

# Dangerous targets: /, /*, ~, $HOME, .., *, .
if echo "$PATHS" | grep -qE '(^|\s)/([\s*]|$)|\$HOME|(^|\s)~|(^|\s)\.\.|^\s*\*(\s|$)|(^|\s)\.(\s|$)'; then
  echo "BLOCKED: Dangerous rm command detected" >&2
  exit 2
fi

exit 0
