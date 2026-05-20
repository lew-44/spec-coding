---
name: spec-tasklist
description: Use when the user mentions "task list", "任务拆分", "任务列表", "work breakdown", "implementation tasks", or needs to decompose architecture into granular work items with estimates and dependencies
---

# Spec Coding: Task List

## Overview

**Announce at start:** "I'm using the spec-tasklist skill to decompose into work items."

Guide the user through filling the 04_Task_List_Template. Convert FIP implementation tasks (T-IDs) into granular work items, each with estimates, acceptance criteria with evidence, commit messages, and dependencies. Enforce the 500 LOC / 4h / MEDIUM complexity thresholds. Read the bundled template: `./template.md` when you need exact placeholder formats.

**Output location**: Save to `specs/[PROJECT_NAME]/TASK_[PROJECT_NAME].md` — same directory as GAP, REQ, and FIP.

**REQUIRED BACKGROUND:** You MUST understand spec-architect — the FIP document provides the T-IDs, phases, and architecture that drive this task decomposition.

Core invariant: no task exceeds any granularity threshold. Every task has concrete evidence-bound acceptance criteria.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load FIP context and extract all T-IDs, phases, dependencies
2. [ ] Fill Project Information (name, branch, issue, objective, reference docs)
3. [ ] Customize Execution Rules (confirm/edit the 8 rules with user)
4. [ ] Phase 0: Pre-Development Setup (3 tasks: env, tools, docs)
5. [ ] Phase 1: Core Implementation (decompose FIP T-IDs, apply granularity checks)
6. [ ] Phase 2: Multi-Environment Deployment (dev→test→staging→prod, 4 tasks)
7. [ ] Phase 3: Integration (E2E validation + regression, 2 tasks)
8. [ ] Phase 4: Monitoring and Documentation (dashboards, alerts, runbooks, 3 tasks)
9. [ ] Summary Statistics (compute totals per phase)
10. [ ] Critical Path (identify longest dependency chain, add 20% buffer)
11. [ ] Risk Mitigation (map FIP risks to specific tasks)
12. [ ] Self-Review (see below)
13. [ ] Verify no task exceeds granularity thresholds
14. [ ] Verify Status Update Protocol is intact
15. [ ] Generate Task List → Auto Task Config handoff

## The Iron Law

<HARD-GATE>
The Status Update Protocol is a HARD GATE. No task dispatch may occur while the previous task's status remains stale in the Task List.

Violating the letter of this protocol is violating the spirit of this protocol.

No exceptions:
- Don't "batch updates at end of phase"
- Don't "update later, I know the status"
- Don't "it was a small task, skip the protocol"
- Don't mark COMPLETED without recording the commit SHA
- Don't start next task without verifying update persisted

| Excuse | Reality |
|--------|---------|
| "I'll update after this next task" | Stale state breaks automated pipelines. Update NOW. |
| "The commit history shows what's done" | Commit log ≠ task status. They serve different audiences. |
| "Status update takes too long" | Status update takes 30 seconds. Debugging stale state takes hours. |
| "Small task, doesn't matter" | Small tasks compound. Every skip degrades tracking accuracy. |
</HARD-GATE>

### Red Flags — STOP and Update

- Task completed but Status field unchanged
- Code committed but no SHA in Task List
- Starting next task while previous shows PENDING
- "I'll batch the updates at the checkpoint"

**Any of these mean: Stop. Update the Task List. Verify. Then continue.**

## Self-Review (MANDATORY before handoff)

After writing the document:

1. **Granularity audit:** Any task >500 LOC, >4h, or HIGH complexity? Decompose it.
2. **Evidence check:** Every acceptance criterion has an `Evidence: ...` line?
3. **Dependency integrity:** All task dependencies reference valid task IDs? No circular deps?
4. **Status Update Protocol:** The hard gate language is present and unmodified?
5. **Critical path:** Correctly computed? 20% buffer added?
6. **Commit messages:** All follow `type(scope): description` format?

Fix issues inline before generating the handoff.

Run these verification commands:
```bash
grep -c 'Evidence:' specs/<project>/TASK_*.md
grep 'Estimated LOC.*[5-9][0-9][0-9]' specs/<project>/TASK_*.md  # >500 LOC → decompose
grep 'Complexity.*HIGH' specs/<project>/TASK_*.md                  # HIGH → decompose
```

## When to Use

```
Is the FIP approved (spec-architect complete)?
  ├─ Yes → Use this skill
  └─ No → "Task list needs approved architecture. Run spec-architect first."

Are there T-IDs to decompose?
  ├─ Yes → Convert each T-ID into one or more list items
  └─ No → Draft tasks directly from FR- IDs
```

- FIP document exists with T-IDs and phases
- User says "task list", "任务", "拆分", "breakdown", "implementation"
- User is about to start coding and needs a work plan
- User needs to estimate effort and identify critical path

Do NOT use when:
- Architecture not designed → run spec-architect first
- Task is trivial (single file, <100 LOC) → just do it
- Tasks already tracked in Jira/Linear with same granularity → skip

## Anti-Pattern: "This Task Is A Quick One, Skip The Protocol"

The Status Update Protocol takes 30 seconds. Debugging stale task state takes hours. The protocol exists because every team that skips it "just this once" for a "quick task" ends up with 15 "quick tasks" whose statuses are all wrong. Small tasks compound — individually negligible, collectively they break automated pipelines. The protocol applies to every task, regardless of size.

## Core Pattern

### Pre-Flight: Load FIP Context

Find the FIP document. It should be in the same project directory:

```bash
ls specs/[PROJECT_NAME]/FIP_*.md 2>/dev/null
```

Extract:
1. Project name, issue, branch, author
2. All T-IDs with descriptions, phase assignments, dependencies, effort estimates
3. Critical path from FIP Section 6
4. Components from FIP Section 2 (for Related Files)
5. Risk register (for Risk Mitigation section)
6. Testing strategy (for test task acceptance criteria)

Share the decomposition plan: "FIP has [N] T-IDs across [M] phases. After granularity checks, this will produce [~N+?] list items. Ready?"

### State Machine

```
LOAD FIP → PROJECT INFO → EXECUTION RULES
  → PHASE 0 (pre-dev: env, tools, docs)
  → PHASE 1 (core implementation, decomposed from FIP Phase 1 T-IDs)
  → PHASE 2 (multi-env deployment, from FIP rollout plan)
  → PHASE 3 (integration, from FIP integration tests)
  → PHASE 4 (monitoring & docs, from FIP observability)
  → SUMMARY STATS → CRITICAL PATH → RISK MITIGATION → HANDOFF
```

### Project Information

Pull from FIP: project name, branch, issue, objective. Reference documents: link GAP, REQ, FIP with actual paths.

### Execution Rules

The template has 8 rules. Customize, don't just copy:

1. Priority + dependency order
2. Phase ordering (0→1→2→3→4)
3. Acceptance criteria validation before COMPLETED
4. Commit after each task (conventional commit format)
5. BLOCKED → escalate within 4 hours
6. Tests required before COMPLETED
7. Deploy order: dev→test→staging→prod
8. Granularity thresholds enforced

Ask: "Do these rules fit your team's workflow? Any to add or remove?"

### Status Update Protocol

This section is unique to the Task List template and non-negotiable. It enforces a hard gate: after every task, update the Task List BEFORE starting the next task. "This protocol prevents the most common automation failure: completed tasks with stale tracking. Keep it as-is unless you have a specific reason to modify."

### Task Decomposition (per T-ID from FIP)

For each T-ID from FIP:

1. **Granularity check first**: estimate LOC, effort, complexity
2. **If any threshold exceeded** → split into subtasks (T-ID → 1.1a, 1.1b, 1.1c)
3. **For each (sub)task**, fill all required fields:

```
Task X.Y: [descriptive title]
Status: PENDING (always start here)
Priority: [HIGH / MEDIUM / LOW] — from FIP critical path analysis
Estimated Time: [≤ 4 hours] — "How long realistically? Round up to nearest 0.5h."
Estimated LOC: [≤ 500] — "How many lines of IaC/code?"
Complexity: [LOW / MEDIUM] — never HIGH (would need further decomposition)
Description: 2-3 sentences — what, why, constraints
Acceptance Criteria: 3-7 items, each with Evidence
Related Files: path + (CREATE | UPDATE | REFERENCE)
Commit Message: type(scope): description — follow conventional commits
Dependencies: task IDs that must complete first
```

### Acceptance Criteria with Evidence

Every criterion MUST include an evidence artifact. Ask for each:

```
"Criterion: [description]. How do you prove this is done?"
→ Evidence: `terraform plan shows 0 changes`
→ Evidence: `curl -s https://alb/health returns 200`
→ Evidence: `pytest test_alb.py -v passes with 0 failures`
```

This is the most important quality gate in the template — no criterion without evidence.

### Phase Structure

**Phase 0: Pre-Development Setup** (3 tasks typical):
- Environment setup, tooling config, documentation review
- "What tools need installing? What config files are needed before any code?"

**Phase 1: Core Implementation** (largest phase):
- Decompose FIP Phase 1 T-IDs into granular tasks
- Group by week/module: "Week 1: [module], Week 2: [module]"
- "I'll draft tasks from the FIP implementation plan. For each: confirm estimate and evidence."

**Phase 2: Multi-Environment Deployment** (4 environments):
- dev → test → staging → prod
- "Production deployment needs explicit approval gate and rollback plan."

**Phase 3: Integration**:
- E2E validation, regression suite
- "What integration scenarios must be verified end-to-end?"

**Phase 4: Monitoring and Documentation**:
- Dashboards, alerts, runbooks, project summary
- "What does the on-call engineer need to know?"

Each phase ends with a checkpoint: validation criteria + risk review questions + decision point.

### Summary Statistics

Fill the summary table: tasks per phase, total estimated time, total LOC. "I'll compute the totals. Actual time gets filled during execution."

### Critical Path

Identify the longest dependency chain. "The critical path is: [list]. Duration: [X] working days. Add 20% buffer for unknowns."

### Risk Mitigation

Pull from FIP risk register. Map risks to specific tasks. "Which tasks carry the most risk? What's the fallback if they go wrong?"

## Granularity Enforcement (Auto-Check)

Before finalizing any task, verify:

```
if (Estimated LOC > 500) → "This task is [X] LOC. Must split."
if (Estimated Time > 4h) → "This task is [X]h. Must split."
if (Complexity == HIGH) → "This is HIGH complexity. Must split or justify."
```

Decomposed tasks use letter suffixes: Task 1.2 → 1.2a, 1.2b, 1.2c.

## Format Rules (Auto-Enforce)

| Rule | Check |
|------|-------|
| Task IDs | Sequential within phase (0.1, 0.2, 1.1, 1.2, ...) |
| Status | Only: PENDING, IN_PROGRESS, COMPLETED, BLOCKED, CANCELLED |
| Priority | Only: HIGH, MEDIUM, LOW |
| Time estimate | ≤ 4 hours, format: "X hours" or "X.Y hours" |
| LOC estimate | ≤ 500 lines |
| Complexity | Only LOW or MEDIUM (HIGH triggers decomposition) |
| Commit message | Conventional commits format: `type(scope): description` |
| Evidence | Every acceptance criterion has `Evidence: ...` |
| Dependencies | Hard deps: "Task X.Y", Soft deps: "Task X.Y (soft)" |
| Related files | Each file tagged: CREATE, UPDATE, or REFERENCE |

## Handoff to Auto Task Config (Template 07)

At completion, output a structured handoff in the standard Spec Coding format:

```
### Task List → Auto Task Config Handoff

| Task ID | Description | Phase | Effort | Priority | Dependencies | Status |
|---------|-------------|-------|--------|----------|-------------|--------|
| 0.1 | [description] | Phase 0 | Xh | HIGH | None | PENDING |
| 1.1 | [description] | Phase 1 | Xh | HIGH | Phase 0 | PENDING |
...

Total: [N] tasks across [M] phases.
Estimated: [X] hours ([Y] working days).
Critical path: 0.1 → 1.1 → ... → 4.1 ([Z] days).
```


## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Acceptance criteria without evidence | Every `- [ ]` needs `Evidence: ...` |
| Tasks too large (>500 LOC or >4h) | Decompose with letter suffixes |
| Skipping Phase 0 (pre-dev setup) | Dev env issues block Phase 1; set up first |
| Missing rollback plan for prod deploy | Task 2.4 MUST include rollback commands |
| Soft dependencies treated as hard | Mark soft deps explicitly |
| No phase checkpoints | Each phase needs validation before next |
| Commit messages don't follow conventional commits | `type(scope): description` |
| Status Update Protocol removed or softened | It's a hard gate — keep it |

## Completion

1. Remove all `<!-- INSTRUCTION: ... -->` comments
2. Verify no task exceeds granularity thresholds
3. Verify every task has evidence-bound criteria
4. Verify critical path is correct
5. Verify Status Update Protocol is intact
6. Output the Task List → Auto Task Config handoff
7. "Task list complete. Ready for execution. Use `/spec-autoconf` to generate the automated execution config, or start executing tasks manually following the Status Update Protocol."
