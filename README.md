# claude-toolkit

My personal [Claude Code](https://docs.anthropic.com/en/docs/claude-code) configuration, versioned in a Git repo.

## Why?

Claude Code stores its config in `~/.claude/`: global instructions, settings, hooks, skills, commands... Problem: it's local, not versioned, and switching machines means starting from scratch.

This repo centralizes everything. A `git clone` + `./install.sh` and you're set — same config everywhere, always up to date.

## What's inside

### Global instructions (`instructions/`)

`CLAUDE.md` and included files that apply to **every project**. This is where cross-project rules go: conventions, tools to use, default behaviors.

- **CLAUDE.md** — entry point, includes other files via `@`
- **RTK.md** — instructions for [RTK](https://github.com/rtk-ai/rtk) (Rust Token Killer), a CLI proxy that cuts token usage by 60-90% on shell commands

### Hooks (`hooks/`)

Scripts automatically executed by Claude Code at specific moments (before a tool call, after a command, etc.).

| Hook | Role |
|---|---|
| `rtk-rewrite.sh` | Rewrites Bash commands through RTK to save tokens |
| `block-dangerous-rm.sh` | Blocks `rm -rf /`, `rm -rf ~`, `rm -rf *` and other dangerous deletions |
| `block-git-danger.sh` | Blocks force push and commit/push/merge/rebase/reset on main/master |
| `block-env-bash.sh` | Blocks access to `.env` files containing secrets |

### Commands (`commands/`)

Reusable slash commands, invocable with `/command-name` in Claude Code.

| Command | Description |
|---|---|
| `/confidence` | Iterative validation loop — scores changes 0-100, fixes weaknesses, loops until threshold |
| `/build` | Execute an implementation plan |
| `/plan_w_team` | Create a detailed plan with team orchestration (agent teams or subagents) |
| `/build_w_team` | Execute a plan by deploying agent teams (parallel Claude Code sessions) |

### Skills (`skills/`)

Persona-based skills that adapt to any project via its `CLAUDE.md`. Each skill is a directory with a `SKILL.md` inside.

| Skill | Role |
|---|---|
| `/product-manager` | PM — feature evaluation, prioritization, specs, user stories |
| `/senior-dev` | Senior developer — implementation, bug fixes, refactoring, testing |
| `/ui-ux-designer` | UI/UX — design audits, visual consistency, Playwright verification |
| `/seo-manager` | SEO — technical SEO, keyword research, on-page optimization |
| `/legal` | Legal — GDPR, cookies, privacy policy, terms of service, compliance |

### Settings (`settings.json`)

The Claude Code configuration itself:

- **Auto mode** — no permission prompts on every tool call
- **Thinking enabled** — extended thinking on by default
- **Safety hooks** — block dangerous rm, git danger, env access
- **RTK hook** — automatic Bash command rewriting
- **Plugins** — commit-commands, code-review, pr-review-toolkit, frontend-design, code-simplifier, seo-analysis-monitoring

## Structure

```
claude-toolkit/
├── instructions/
│   ├── CLAUDE.md              # Global instructions (includes RTK.md)
│   └── RTK.md                 # RTK config (token savings)
├── hooks/
│   ├── rtk-rewrite.sh         # RTK rewrite hook
│   ├── block-dangerous-rm.sh  # Blocks dangerous rm
│   ├── block-git-danger.sh    # Blocks force push + ops on main
│   └── block-env-bash.sh      # Blocks .env access
├── commands/
│   ├── confidence.md          # /confidence — validation loop
│   ├── build.md               # /build — execute a plan
│   ├── plan_w_team.md         # /plan_w_team — create plan with team
│   └── build_w_team.md        # /build_w_team — execute with agent teams
├── skills/
│   ├── product-manager/        # /product-manager — PM persona
│   ├── senior-dev/             # /senior-dev — Developer persona
│   ├── ui-ux-designer/         # /ui-ux-designer — Designer persona
│   ├── seo-manager/            # /seo-manager — SEO persona
│   └── legal/                  # /legal — Legal expert persona
├── settings.json               # Claude Code settings
├── install.sh                  # Installation script (symlinks)
└── README.md
```

## Installation

### Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- [rtk](https://github.com/rtk-ai/rtk#installation) installed (`cargo install rtk`)
- `jq` installed (`brew install jq`)

### Setup

```bash
git clone git@github.com:aureliendrr/claude-toolkit.git ~/code/perso/claude-toolkit
cd ~/code/perso/claude-toolkit
./install.sh
```

The script creates symlinks from `~/.claude/` to this repo:

| Source | Symlink |
|---|---|
| `instructions/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `instructions/RTK.md` | `~/.claude/RTK.md` |
| `hooks/*.sh` | `~/.claude/hooks/*.sh` |
| `commands/*.md` | `~/.claude/commands/*.md` |
| `skills/*.md` | `~/.claude/skills/*.md` |
| `settings.json` | `~/.claude/settings.json` |

Existing files are backed up as `.bak` before being replaced.

Restart Claude Code after install.

## Daily usage

### Edit config

Edit files **in this repo**, not in `~/.claude/` (those are symlinks). Then:

```bash
git add -A && git commit -m "update config" && git push
```

On another machine: `git pull` and you're up to date.

### Add a command

Create a `.md` in `commands/` then re-run `./install.sh` to create the symlink.

### Add a skill

Create a directory in `skills/` with a `SKILL.md` inside, then re-run `./install.sh` to create the symlink.

### Add a global instruction

Create a `.md` in `instructions/`, then add `@filename.md` in `instructions/CLAUDE.md`. Re-run `./install.sh` if it's a new file to symlink.

### Sync across machines

```bash
# Machine A: push changes
git push

# Machine B: pull
git pull
# No need to re-run install.sh — symlinks already point to the right files
```
