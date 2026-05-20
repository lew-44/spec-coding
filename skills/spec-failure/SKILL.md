---
name: spec-failure
description: Use when the user mentions "failure patterns", "故障模式", "deployment failures", "pre-deployment checklist", "known issues", or hits the same deployment error across multiple environments
---

# Spec Coding: Failure Patterns

## Overview

**Announce at start:** "I'm using the spec-failure skill to document failure patterns."

**REQUIRED BACKGROUND:** You MUST understand spec-architect — the FIP risk register and component architecture seed the failure patterns and checklist categories.

Guide the user through filling the 06_Failure_Patterns_Template. Document known deployment failure modes with symptoms, root causes, solutions, and prevention. Build a pre-deployment checklist of runnable validation scripts. Read the bundled template: `./template.md`.

**Output location**: Save to `specs/_shared/FAILURE_[PLATFORM].md`. This is a living platform-level document — one failure pattern library updated continuously. If it already exists, append new patterns rather than replacing.

This is referenced by FIP Section 5 (Risk Assessment) and by Task List Phase 4 (Monitoring). It's a living document — updated after every environment deployment.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load FIP risk register and component architecture
2. [ ] Pre-Deployment Checklist (6 runnable bash scripts)
3. [ ] IAM Failure Patterns (Symptom → Root Cause → Solution → Prevention)
4. [ ] Network Failure Patterns
5. [ ] Container/Compute Failure Patterns
6. [ ] Load Balancer Failure Patterns
7. [ ] Database Failure Patterns (if applicable)
8. [ ] CI/CD Failure Patterns (if applicable)
9. [ ] Deployment Sequence with checkpoints
10. [ ] Failure Recovery Flowchart (ASCII or Mermaid)
11. [ ] Quick Diagnosis Table (Symptom → Likely Cause → Check Command)
12. [ ] Self-Review (see below)

<HARD-GATE>
Every failure pattern must have all 4 components: Symptom, Root Cause, Solution, Prevention. Every checklist item must be a runnable command, not pseudocode.
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

1. **Pattern completeness:** Every pattern has Symptom → Root Cause → Solution → Prevention?
2. **Checklist executability:** Every check can be copied and run in a terminal?
3. **Checkpoint completeness:** Each deployment step has a verification checkpoint?

Fix issues inline.

```bash
grep -c 'Symptom' specs/_shared/FAILURE_*.md
grep -c 'Root Cause' specs/_shared/FAILURE_*.md           # should = Symptom count
grep -c 'Prevention' specs/_shared/FAILURE_*.md           # should = Symptom count
```

## When to Use

- During FIP risk assessment (spec-architect Section 5)
- Before first deployment to a new environment
- After a deployment failure (capture what was learned)
- User says "failure patterns", "故障", "checklist", "known issues"

Skip if the platform has no deployment history yet (return to this after first deployment).

## Core Pattern

### Pre-Flight

First, check if failure patterns already exist:
```bash
ls specs/_shared/FAILURE_*.md 2>/dev/null
```
If found: "Existing failure patterns found. I'll add new patterns from this project."

Then check FIP risk register (RISK- entries) and architecture components. "I'll seed failure patterns from FIP risks and common infrastructure failure modes."

### State Machine

```
LOAD FIP → HEADER → OVERVIEW + KEY INSIGHT
  → PRE-DEPLOYMENT CHECKLIST (6 runnable scripts)
  → FAILURE PATTERNS (by category: IAM, Network, Container, LB, Database, CI/CD)
  → DEPLOYMENT SEQUENCE (with checkpoints)
  → FAILURE RECOVERY FLOWCHART
  → QUICK DIAGNOSIS TABLE
```

### Key Sections

**Pre-Deployment Checklist** (Section 0): 6 bash scripts, each checking one dimension. "What must be true before you run `terraform apply`?" Draft runnable validation scripts for: IAM roles, network connectivity, container registry, TLS certificates, database access, monitoring.

**Failure Patterns** (per category): Each pattern follows: Symptom → Root Cause → Solution → Prevention. "What failures have you seen? For each: what did it look like, what caused it, how did you fix it, how do you prevent it?"

Common categories to seed:
- IAM: permission denied, missing role, cross-account access
- Network: security group misconfig, DNS resolution, VPC peering
- Container: image pull failure, task startup timeout, health check flapping
- Load Balancer: target group unhealthy, TLS cert mismatch
- Database: connection timeout, credential rotation

**Deployment Sequence**: Ordered steps with checkpoints. "What order do things deploy? What checkpoint validates each step?"

**Failure Recovery Flowchart**: Mermaid or ASCII. "If deployment fails, what's the diagnosis sequence?"

### Format Rules

| Rule | Check |
|------|-------|
| Pattern format | Symptom → Root Cause → Solution → Prevention, all 4 required |
| Checklist scripts | Runnable bash, not pseudocode |
| Quick diagnosis | Table: Symptom | Likely Cause | Check Command |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Patterns without prevention | Every failure must have a "how to prevent" line |
| Checklist that can't run | Every check must be an executable command |
| Only documenting happy path | Include error states for every deployment step |
| Not updating after new failures | This is a living document — update after every incident |

## Completion

1. Remove INSTRUCTION comments
2. Set status to "Active" (living document)
3. "Failure patterns documented. Update this after every deployment. The pre-deployment checklist should run in CI/CD."
