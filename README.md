# claude-toolkit

Personal Claude Code configuration — instructions, hooks, and skills versioned in one place.

## Structure

```
instructions/     # Global CLAUDE.md + included files (RTK.md, etc.)
hooks/            # Hook scripts (referenced by settings.json)
skills/           # Custom skills (.md files)
```

## Setup

```bash
chmod +x install.sh
./install.sh
```

This creates symlinks from `~/.claude/` to this repo. Existing files are backed up as `.bak`.

## Adding a skill

Drop a `.md` file in `skills/`, then re-run `./install.sh`.

## Note

`settings.json` is NOT managed here (it contains local preferences and plugin toggles that vary per machine). Edit it directly in `~/.claude/settings.json`.
