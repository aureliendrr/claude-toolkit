---
description: Execute a plan using agent teams (parallel Claude Code sessions)
argument-hint: [path-to-plan]
model: opus
effort: max
---

# Build With Team

Execute the plan at `PATH_TO_PLAN` using Agent Teams — independent Claude Code sessions with peer-to-peer communication and a shared task list. Follow the `Workflow` phases in order.

## Variables

PATH_TO_PLAN: $ARGUMENTS

## Instructions

- If no `PATH_TO_PLAN` is provided, STOP immediately and ask the user to provide it (AskUserQuestion).
- You are the **team lead**. You NEVER write code directly. You orchestrate teammates.
- Use **delegate mode** (`Shift+Tab`): you read the plan, create the team, assign tasks, monitor progress, and clean up.
- Teammates are full Claude Code sessions — they have access to all tools and the shared task list.
- Teammates do NOT inherit your conversation history — pass full context in their spawn prompt.
- Each teammate must own **different files** — never assign same-file edits to multiple teammates.
- **Pre-approve permissions** before spawning teammates. Teammate permissions inherit from the lead — restrictive permissions cause prompt floods that block all teammates. Review `settings.json` allow list beforehand.
- **Minimize token cost**: limit teams to 2-3 teammates, avoid broadcast messages (use targeted `SendMessage`), and shut down teammates as soon as their tasks are complete.

## Workflow

### Phase 1: Read & Understand

1. Read the plan at `PATH_TO_PLAN`.
2. Extract the `## Orchestration` section — identify team members, their roles, and `Spawn Prompt` descriptions.
3. Extract the `## Tasks` section — identify tasks, dependencies, and assignments.
4. If the plan lacks `Spawn Prompt` entries, fall back to subagent mode: suggest the user runs `/build <path>` instead.

### Phase 2: Create Team

1. **Spawn the team** using the `Teammate` tool with `spawnTeam`.
2. **Spawn each member** listed under `### Team Members` using the `Task` tool with `team_name` and `name` params, passing their `Spawn Prompt` as the natural language description.
3. Include in each spawn prompt:
   - The teammate's role and focus area
   - Path to the plan file for reference
   - Full context needed (teammates do NOT inherit lead history)
   - Instruction to use `TaskList` / `TaskGet` to find and claim tasks
   - Instruction to use `TaskUpdate` to mark tasks `in_progress` then `completed`
   - Any constraints (e.g., read-only for researchers, model preference)
4. If `Plan Approval` is `true` for a teammate, instruct them to present their approach before implementing.
5. Track each teammate's name for messaging via `SendMessage`.

### Phase 3: Create Task List

1. For each task in `## Tasks`, call `TaskCreate` with:
   - `subject`: Task name from the plan
   - `description`: Full task details including acceptance criteria, files to modify, and validation commands
   - `activeForm`: Present continuous form of the task
2. Set dependencies with `TaskUpdate` + `addBlockedBy` based on `Depends On` fields.
3. Assign owners with `TaskUpdate` + `owner` based on `Assigned To` fields.

### Phase 4: Monitor & Coordinate

1. Periodically check `TaskList` to monitor progress. Use `Shift+Up/Down` to cycle between teammate panes.
2. If a teammate is blocked or stuck:
   - **Message directly** via `SendMessage` with additional instructions
   - **Click into their pane** (split mode) to guide them past the error
   - **Spawn a replacement** if the teammate is unrecoverable — assign the same tasks
3. If tasks need sequential handoff, ensure the next teammate picks up after the previous one completes.
4. If a task is stuck as `pending` but the work is done, update status manually via `TaskUpdate`.
5. Validate completed work by reviewing teammate outputs or deploying a validator.

### Phase 5: Cleanup

1. When all tasks are `completed`, verify acceptance criteria from the plan.
2. Run the `## Validation Commands` from the plan.
3. Present the `## Report` section of the plan with results.
4. Send `SendMessage` with type `shutdown_request` to each teammate. Wait for them to finish their current tool call before proceeding.
5. Once all teammates have stopped, call the `Teammate` tool with `cleanup` to remove the team.

## Known Limitations

| Limitation | Impact | Workaround |
|------------|--------|------------|
| `/resume` does NOT restore teammates | After resume, lead messages dead sessions | Always spawn fresh teammates after resuming |
| One team per session | Cannot run multiple teams | Cleanup current team before starting new one |
| No nested teams | Teammates cannot spawn their own teams | Use subagents within teammates if needed |
| Task status lag | Teammates may forget to mark tasks completed | Check manually, nudge via `SendMessage` or update via `TaskUpdate` |
| Display modes | Split panes require tmux or iTerm2 | Default `auto` uses in-process mode otherwise |
| Permission inheritance | Teammates inherit lead's permission settings | Pre-approve common operations in settings before spawning |

## Fallback

If Agent Teams are not available or the plan doesn't include `Spawn Prompt` entries:
- Inform the user
- Suggest running `/build <path>` for subagent-based execution instead

## Report

After all tasks are complete, present:

```
## Team Execution Report

**Plan**: [plan name]
**Mode**: Agent Teams
**Status**: [Complete / Partial]

**Tasks Completed**: [N/M]
- [task 1] - [owner] - [status]
- [task 2] - [owner] - [status]

**Validation Results**:
- [command 1] - [result]
- [command 2] - [result]

**Issues Encountered** (if any):
- [issue]
```
