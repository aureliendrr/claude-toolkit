#!/bin/bash
# Block Bash commands accessing .env files (except .env.sample, .env.example, .overmind.env)
# Triggered only on: Bash(*.env*)
set -euo pipefail

COMMAND=$(jq -r '.tool_input.command // ""')

# Git/gh commands mentioning .env in messages/args are not file access
echo "$COMMAND" | grep -qE '^\s*(git|gh)\b' && exit 0

# Strip safe variants, then check if .env still appears
SANITIZED=$(echo "$COMMAND" | sed -E 's/\.overmind\.env//g; s/\.env\.(sample|example)//g')

if echo "$SANITIZED" | grep -qE '\.env\b'; then
  echo "BLOCKED: Access to .env files containing sensitive data is prohibited" >&2
  echo "Use .env.sample for template files instead" >&2
  exit 2
fi

exit 0
