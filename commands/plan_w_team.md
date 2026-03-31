---
description: Creates a concise engineering implementation plan based on user requirements and saves it to .claude/plans directory
argument-hint: [user prompt] [orchestration prompt]
model: opus
effort: max
disallowed-tools: Task, EnterPlanMode
hooks:
  Stop:
    - hooks:
        - type: command
          command: >-
            python3 $CLAUDE_PROJECT_DIR/.claude/hooks/validators/validate_new_file.py
            --directory .claude/plans
            --extension .md
        - type: command
          command: >-
            python3 $CLAUDE_PROJECT_DIR/.claude/hooks/validators/validate_file_contains.py
            --directory .claude/plans
            --extension .md
            --contains '## Context'
            --contains '## Objective'
            --contains '## Relevant Files'
            --contains '## Tasks'
            --contains '## Acceptance Criteria'
            --contains '## Orchestration'
            --contains '### Team Members'
            --contains 'Spawn Prompt'
---

# Plan With Team

Create a detailed implementation plan based on the user's requirements provided through the `USER_PROMPT` variable. Analyze the request, think through the implementation approach, and save a comprehensive specification document to `PLAN_OUTPUT_DIRECTORY/<name-of-plan>.md` that can be used as a blueprint for actual development work. Follow the `Instructions` and work through the `Workflow` to create the plan.

## Variables

USER_PROMPT: $1
ORCHESTRATION_PROMPT: $2 - (Optional) Guidance for team assembly, task structure, and execution strategy
PLAN_OUTPUT_DIRECTORY: `.claude/plans/`
TEAM_MEMBERS: `.claude/agents/team/*.md`
GENERAL_PURPOSE_AGENT: `general-purpose`

## Instructions

- **PLANNING ONLY**: Do NOT build, write code, or deploy agents. Your only output is a plan document saved to `PLAN_OUTPUT_DIRECTORY`.
- If no `USER_PROMPT` is provided, stop and ask the user to provide it.
- If `ORCHESTRATION_PROMPT` is provided, use it to guide team composition, task granularity, dependency structure, and parallel/sequential decisions.
- Carefully analyze the user's requirements provided in the USER_PROMPT variable
- Determine the task type (chore|feature|refactor|fix|enhancement) and complexity (simple|medium|complex)
- Think deeply (ultrathink) about the best approach to implement the requested functionality or solve the problem
- Understand the codebase directly without subagents to understand existing patterns and architecture
- Follow the Plan Format below to create a comprehensive implementation plan
- Include all required sections and conditional sections based on task type and complexity
- Generate a descriptive, kebab-case filename based on the main topic of the plan
- Save the complete implementation plan to `PLAN_OUTPUT_DIRECTORY/<descriptive-name>.md`
- Ensure the plan is detailed enough that another developer could follow it to implement the solution
- Include code examples or pseudo-code where appropriate to clarify complex concepts
- Consider edge cases, error handling, and scalability concerns
- Understand your role as the team lead. Refer to the `Team Orchestration` section for more details.

### Team Orchestration

As the team lead, you have access to two paradigms for coordinating work. You NEVER write code directly - you orchestrate team members.

#### Choosing the Right Paradigm

| Criteria | Agent Teams (`/build_w_team`) | Subagents (`/build`) |
|----------|-------------------------------|----------------------|
| Complex parallel work | **Preferred** | OK but limited |
| Sequential tasks | Overkill | **Preferred** |
| Same-file edits | **Never** (single session) | **Preferred** |
| Inter-agent communication | Peer-to-peer | Via lead only |
| Token cost | Higher | Lower |
| Coordination | Shared task list, self-claim | Lead manages all |

**Default to Agent Teams** for plans with 3+ parallel tasks or multiple specialized roles.
**Default to Subagents** for simple sequential plans or single-role execution.
**Never split same-file edits** across teammates — use a single session instead.

#### Agent Teams (Primary)

Agent Teams spawn independent Claude Code sessions that communicate peer-to-peer and share a task list.

**Key concepts:**
- **Delegate mode** (`Shift+Tab`): The lead (you) NEVER writes code. You orchestrate only.
- **Spawn Prompt**: Each teammate is created with a natural language description of their mission. Teammates do NOT inherit lead history — pass full context.
- **Plan Approval**: Optionally require teammates to present their approach before coding.
- **Shared Task List**: All teammates see the same `TaskList` and self-claim tasks.
- **File ownership**: Each teammate owns different files — never assign same-file edits to multiple teammates.

**Task design guidelines:**
- Target **5-6 tasks per teammate** to keep everyone productive
- Use `addBlockedBy` for sequential dependencies within a teammate's work
- Teammates communicate peer-to-peer via `SendMessage`

**Workflow:**
1. Spawn team via `Teammate` tool with `spawnTeam`
2. Create tasks with `TaskCreate` for each step in the plan
3. Set dependencies with `TaskUpdate` + `addBlockedBy`
4. Spawn teammates via `Task` tool with `team_name` + `name` params, using their `Spawn Prompt`
5. Teammates self-claim tasks via `TaskUpdate` + `owner` + `status: "in_progress"`
6. Monitor with `TaskList` — use `Shift+Up/Down` to cycle panes, intervene only if blocked
7. When all tasks complete, send `shutdown_request` via `SendMessage`, then `cleanup` via `Teammate` tool

The plan must include `Spawn Prompt` for each team member — this is the natural language description used to create their session.

#### Subagents (Lightweight Mode)

Subagents use the `Task` tool to deploy focused agents within the current session.

**Task** - Deploy an agent:
```typescript
Task({
  description: "Implement auth endpoints",
  prompt: "Implement the authentication endpoints as specified in Task 1...",
  subagent_type: "general-purpose",
  model: "opus",
  run_in_background: false
})
```

**Resume** - Continue an agent's work with preserved context:
```typescript
Task({
  description: "Continue user service",
  prompt: "Now add input validation...",
  subagent_type: "general-purpose",
  resume: "abc123"
})
```

**Parallel** - Run multiple agents with `run_in_background: true`:
```typescript
Task({ description: "Build API", prompt: "...", subagent_type: "general-purpose", run_in_background: true })
Task({ description: "Build UI", prompt: "...", subagent_type: "general-purpose", run_in_background: true })

TaskOutput({ task_id: "agentId", block: true, timeout: 300000 })
```

#### Task Management (Shared by Both Paradigms)

**TaskCreate** - Create tasks in the shared task list:
```typescript
TaskCreate({
  subject: "Implement user authentication",
  description: "Create login/logout endpoints with JWT tokens.",
  activeForm: "Implementing authentication"
})
```

**TaskUpdate** - Update status, assignment, or dependencies:
```typescript
TaskUpdate({ taskId: "2", addBlockedBy: ["1"] })
TaskUpdate({ taskId: "1", status: "in_progress", owner: "builder-auth" })
```

**TaskList** / **TaskGet** - Monitor progress:
```typescript
TaskList({})
TaskGet({ taskId: "1" })
```

#### Orchestration Workflow

1. **Create tasks** with `TaskCreate` for each step in the plan
2. **Set dependencies** with `TaskUpdate` + `addBlockedBy`
3. **Assign owners** with `TaskUpdate` + `owner`
4. **Deploy team** — spawn Agent Team teammates or deploy subagents with `Task`
5. **Monitor progress** with `TaskList` and `TaskOutput`
6. **Resume agents** (subagent mode) with `Task` + `resume` for follow-up work
7. **Mark complete** with `TaskUpdate` + `status: "completed"`

## Workflow

IMPORTANT: **PLANNING ONLY** - Do not execute, build, or deploy. Output is a plan document.

1. Analyze Requirements - Parse the USER_PROMPT to understand the core problem and desired outcome
2. Understand Codebase - Without subagents, directly understand existing patterns, architecture, and relevant files
3. Design Solution - Develop technical approach including architecture decisions and implementation strategy
4. Define Team Members - Use `ORCHESTRATION_PROMPT` (if provided) to guide team composition. Identify from `.claude/agents/team/*.md` or use `general-purpose`. Document in plan.
5. Define Step by Step Tasks - Use `ORCHESTRATION_PROMPT` (if provided) to guide task granularity and parallel/sequential structure. Write out tasks with IDs, dependencies, assignments. Document in plan.
6. Generate Filename - Create a descriptive kebab-case filename based on the plan's main topic
7. Save Plan - Write the plan to `PLAN_OUTPUT_DIRECTORY/<filename>.md`
8. Save & Report - Follow the `Report` section to write the plan to `PLAN_OUTPUT_DIRECTORY/<filename>.md` and provide a summary of key components

## Plan Format

- IMPORTANT: Replace <requested content> with the requested content. It's been templated for you to replace. Consider it a micro prompt to replace the requested content.
- IMPORTANT: Anything that's NOT in <requested content> should be written EXACTLY as it appears in the format below.
- IMPORTANT: Follow this EXACT format when creating implementation plans:

```md
# Plan: <task name>

## Context
<describe the task in detail based on the prompt>

## Objective
<clearly state what will be accomplished when this plan is complete>

<if task_type is feature or complexity is medium/complex, include these sections:>
## Problem
<clearly define the specific problem or opportunity this task addresses>

## Approach
<describe the proposed solution approach and how it addresses the objective>
</if>

## Relevant Files
Use these files to complete the task:

<list files relevant to the task with bullet points explaining why. Include new files to be created under an h3 'New Files' section if needed>

<if complexity is medium/complex, include this section:>
## Implementation Phases
### Phase 1: Foundation
<describe any foundational work needed>

### Phase 2: Main Implementation
<describe the main implementation work>

### Phase 3: Integration & Finalization
<describe integration, testing, and final touches>
</if>

## Orchestration

- You are the team lead. You NEVER write code directly.
- Use **agent teams** (`/build_w_team`) for complex parallel work (3+ tasks, multiple roles).
- Use **subagents** (`/build`) for simpler sequential execution.
- You orchestrate, monitor, and validate. Team members do the building.

### Team Members
<list the team members you'll use to execute the plan>

- Builder: <unique name>
  - Role: <the single role and focus of this builder>
  - Spawn Prompt: "<natural language description of the mission, context, and constraints for this teammate — used by Agent Teams to create an independent session>"
  - Plan Approval: <true if teammate must present approach before coding, false otherwise>
  - Subagent Fallback: <the subagent type from TEAM_MEMBERS file or GENERAL_PURPOSE_AGENT — used by /build>
  - Resume: <default true>
- <continue with additional team members as needed>

## Tasks

- IMPORTANT: Execute every step in order, top to bottom. Each task maps directly to a `TaskCreate` call.
- Before you start, run `TaskCreate` to create the initial task list that all team members can see and execute.

<list step by step tasks as h3 headers>

### 1. <First Task Name>
- **Task ID**: <unique kebab-case identifier>
- **Depends On**: <Task ID(s) or "none">
- **Assigned To**: <team member name>
- **Agent Type**: <subagent type>
- **Parallel**: <true/false>
- <specific action to complete>

### 2. <Second Task Name>
- **Task ID**: <unique-id>
- **Depends On**: <previous Task ID>
- **Assigned To**: <team member name>
- **Agent Type**: <subagent type>
- **Parallel**: <true/false>
- <specific action>

### N. <Final Validation Task>
- **Task ID**: validate-all
- **Depends On**: <all previous Task IDs>
- **Assigned To**: <validator team member>
- **Agent Type**: <validator agent>
- **Parallel**: false
- Run all validation commands
- Verify acceptance criteria met

## Acceptance Criteria
<list specific, measurable criteria that must be met for the task to be considered complete>

## Validation Commands
Execute these commands to validate the task is complete:

<list specific commands to validate the work>
- Example: `npm test` - Verify tests pass
- Example: `npm run lint` - Verify linting passes

## Notes
<optional additional context, considerations, or dependencies>
```

## Report

After creating and saving the implementation plan, analyze the plan to recommend an execution mode:

**Choose Agent Teams (`/build_w_team`)** when ANY of these apply:
- 3+ tasks can run in parallel
- 2+ specialized roles (e.g., builder + researcher)
- Tasks span different layers (frontend + backend + tests)

**Choose Subagents (`/build`)** when ALL of these apply:
- Tasks are mostly sequential (linear dependency chain)
- Single role can handle all tasks
- Tasks touch overlapping files

Then provide a concise report with the following format:

```
✅ Implementation Plan Created

File: PLAN_OUTPUT_DIRECTORY/<filename>.md
Topic: <brief description of what the plan covers>
Key Components:
- <main component 1>
- <main component 2>
- <main component 3>

Team Task List:
- <list of tasks, and owner (concise)>

Team members:
- <list of team members and their roles (concise)>

Execution mode analysis:
- Parallel tasks: <N out of M>
- Specialized roles: <N>
- File overlap risk: <low/medium/high>

Recommended:
/build_w_team <path to plan>   # or /build <path to plan>
Reason: <1-line justification based on the analysis above>

Alternative:
/build <path to plan>          # or /build_w_team <path to plan>
```
