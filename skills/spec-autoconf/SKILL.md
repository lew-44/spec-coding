---
name: spec-autoconf
description: Use when the user mentions "auto task config", "自动化执行", "Sub-Agent execution", "Orchestrator", "YAML task config", or wants to configure automated task dispatch with status tracking enforcement
---

# Spec Coding: Auto Task Configuration

## Overview

**Announce at start:** "I'm using the spec-autoconf skill to configure automated execution."

Guide the user through filling the 07_Auto_Task_Config_Template. Generate the YAML configuration that drives automated task execution via the Sub-Agent architecture. Read the bundled template: `./template.md` when you need exact placeholder formats.

**Output location**: Save the runnable YAML to `specs/[PROJECT_NAME]/AUTO_TASK_CONFIG.yaml` — same directory as the Task List it configures. The filled template document goes to `specs/[PROJECT_NAME]/AUTOCONFIG_[PROJECT_NAME].md`.

**REQUIRED BACKGROUND:** You MUST understand spec-tasklist — the Task List provides the tasks, phases, and Status Update Protocol that this configuration enforces.

This is a specification template — it defines the config schema and contracts for an automated execution system. It does NOT provide the execution engine. Teams must supply their own scheduler, Sub-Agent runtime, state storage, and Git integration.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load Task List context (tasks, phases, branch, environment order)
2. [ ] Design Philosophy confirmation (semi-auto vs full-auto)
3. [ ] Architecture Overview (Orchestrator + Sub-Agent model diagram)
4. [ ] YAML execution config (mode, parallel_limit, timeout)
5. [ ] YAML sub_agent config (model, context_limit, isolation_level)
6. [ ] YAML branch + commit config (base, naming_pattern, commit_strategy)
7. [ ] YAML status_tracking config (hard gate: true, state_file_path, verification)
8. [ ] YAML blocking_conditions (error_rate, timeout, dependency_failure)
9. [ ] YAML environments config (dev/test/staging/prod, approval gates for prod)
10. [ ] YAML validation config (pre/post task checks)
11. [ ] Prompt templates per task type (system_prompt, task_context, execution_steps)
12. [ ] Exception handling config
13. [ ] Self-Review (see below)
14. [ ] Validate against field reference (Section 4 of template)
15. [ ] Copy final YAML to AUTO_TASK_CONFIG.yaml

## The Iron Law

<HARD-GATE>
status_update_hard_gate MUST remain true. Never disable this gate.

This gate enforces: no task dispatch until previous task status is verified written.
Disabling it breaks the automated execution pipeline's ability to track progress.

No exceptions:
- Don't disable it "for faster execution"
- Don't set it to false in dev "because it's just dev"
- Don't bypass it "for simple tasks"

| Excuse | Reality |
|--------|---------|
| "Semi-auto mode means manual updates" | Semi-auto still needs status tracking for the orchestrator. |
| "I'll re-enable it after this batch" | Gates disabled "temporarily" are never re-enabled. |
| "The Sub-Agent can't handle the protocol" | Then the Sub-Agent prompt template is wrong. Fix the template, not the gate. |
</HARD-GATE>

### Red Flags — STOP

- Config has `status_update_hard_gate: false`
- `approval_required` is false for prod environment
- Branch name doesn't match Task List branch

**Any of these mean: Stop. Fix the config. Validate against the field reference.**

## Self-Review (MANDATORY before handoff)

1. **YAML validity:** Parse the YAML — no syntax errors, no placeholder values?
2. **Gate check:** status_update_hard_gate is true?
3. **Prod gate:** approval_required is true for prod environment?
4. **Branch match:** Config branch name matches Task List branch?
5. **Prompt completeness:** Every task type has a prompt template with execution_steps?

Fix issues inline.

```bash
grep 'status_update_hard_gate' specs/<project>/AUTO_TASK_CONFIG.yaml  # must be true
grep 'approval_required' specs/<project>/AUTO_TASK_CONFIG.yaml        # prod must be true
python -c "import yaml; yaml.safe_load(open('specs/<project>/AUTO_TASK_CONFIG.yaml'))"
```

## When to Use

- Task list (Template 04) is complete
- User wants to automate task execution
- User says "automation", "自动", "auto task", "Sub-Agent", "YAML config"
- User mentions Template 07 or the v2 architecture

Skip if execution will be fully manual (no automation pipeline).

## Core Pattern

### Pre-Flight

Find the Task List in the project directory:
```bash
ls specs/[PROJECT_NAME]/TASK_*.md 2>/dev/null
```
"Task list has [N] tasks across [M] phases. I'll generate the YAML configuration for automated execution."

### State Machine

```
LOAD TASK LIST → HEADER → DESIGN PHILOSOPHY
  → ARCHITECTURE OVERVIEW (Orchestrator + Sub-Agent model)
  → YAML CONFIG (execution, sub_agent, branch, commit, status_tracking, blocking_conditions, environments, validation)
  → PROMPT TEMPLATES (per task type)
  → EXECUTION LIFECYCLE → EXCEPTION HANDLING
  → FIELD REFERENCE → VALIDATE
```

### Key Sections

**Design Philosophy**: "This is v2 Sub-Agent architecture. Orchestrator dispatches, Sub-Agents execute in isolation, status update is a hard gate. Does this match your workflow?"

**Architecture Overview** (Mermaid): Orchestrator → Sub-Agent pool, status state machine (PENDING → DISPATCHED → IN_PROGRESS → COMPLETED/FAILED/BLOCKED).

**YAML Configuration** (the core):
- `execution`: mode (semi-auto/full-auto), parallel_limit, timeout
- `sub_agent`: model, context_limit, skill_set, isolation_level
- `branch`: base, naming_pattern, commit_strategy
- `commit`: format (conventional commits), sign_off, push_behavior
- `status_tracking`: update_protocol (hard gate reference), state_file_path, verification_method
- `blocking_conditions`: error_rate_threshold, timeout, dependency_failure
- `environments`: per-environment config (dev/test/staging/prod) with approval gates
- `validation`: pre_task_checks, post_task_checks, acceptance_criteria_verification

"Pull values from Task List: branch name, commit format, environment order. Ask for: execution mode (semi-auto recommended initially), sub-agent model (Haiku for simple, Sonnet for complex), parallel limit."

**Prompt Templates**: Per task type (terraform apply, test run, doc update). Each template has: system_prompt, task_context, execution_steps, output_format, error_handling.

**Status Update Hard Gate**: Reference the Task List Status Update Protocol. "This config enforces: no task dispatch until previous task status is verified written. Keep this gate active unless you have a documented exception."

**Exception Handling**: What happens on task failure, timeout, blocking condition. "On failure: retry [N] times with [strategy], then escalate to [channel]."

### Format Rules

| Rule | Check |
|------|-------|
| YAML syntax | Valid, no placeholder values left |
| All task phases covered | Phase 0-4 tasks present in config |
| Status update gate | `status_update_hard_gate: true` |
| Branch name matches | Config branch = Task List branch |
| Environment order | dev → test → staging → prod |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Config has placeholder values | Every field must be a concrete value |
| Parallel limit too high | Start with 2, increase after validation |
| Missing approval gate for prod | Prod must have `approval_required: true` |
| Status update gate disabled | Never disable — this breaks automated tracking |
| Prompt templates too vague | Include exact commands and expected output format |

## Completion

1. Remove INSTRUCTION comments
2. Copy YAML block into `AUTO_TASK_CONFIG.yaml`
3. Validate against field reference (Section 4 of template)
4. "Auto task config complete. This YAML file is the input contract for your execution engine. The Status Update Protocol hard gate is active — tasks will not be dispatched until previous status is confirmed written."
