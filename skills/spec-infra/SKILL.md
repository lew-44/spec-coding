---
name: spec-infra
description: Use when the user mentions "dependency rules", "部署依赖", "environment promotion", "deployment blockers", "infra dependencies", or needs to define multi-environment deployment ordering and safety gates
---

# Spec Coding: Infrastructure Dependency Rules

## Overview

**Announce at start:** "I'm using the spec-infra skill to define deployment dependency rules."

**REQUIRED BACKGROUND:** You MUST understand spec-architect — the FIP architecture defines the components, environments, and deployment order that dependency rules constrain.

Guide the user through filling the 08_Infra_DevOps_Dependency_Rules_Template. Define environment promotion order, component deployment dependencies, hard/soft blockers, naming/tagging dependencies, and validation checklists. Read the bundled template: `./template.md`.

**Output location**: Save to `specs/_shared/DEPS_[PLATFORM].md`. This is a platform-level document — one set of deployment dependency rules shared across all projects. If it already exists, update the relevant sections rather than creating a new document.

This template constrains FIP Section 1 (Architecture Design) and is referenced by Task List for deployment ordering. It enforces: dev → test → staging → prod, never skip an environment.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load FIP architecture (components, environments, deployment order)
2. [ ] Environment Promotion rules (dev→test→staging→prod, 6 isolation rules)
3. [ ] Component Dependency Matrix (Component A depends on Component B)
4. [ ] Deployment Blockers (🔴 HARD / 🟡 SOFT / 🟢 ADVISORY)
5. [ ] Naming & Tagging Dependencies (reference Template 05)
6. [ ] Pre-Deploy Validation Checklist (6 checks)
7. [ ] Post-Deploy Validation Checklist (6 checks)
8. [ ] Environment Readiness Checklist (per environment)
9. [ ] Rollback Checklist
10. [ ] Common Patterns (new service onboarding, DB migration, multi-region)
11. [ ] Self-Review (see below)

<HARD-GATE>
Never skip an environment. Deployment order is dev → test → staging → prod, always.
Prod must have explicit approval gate and rollback plan.
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

1. **Environment order:** dev → test → staging → prod enforced? No skip allowed?
2. **Hard blocker audit:** Every HARD BLOCKER has a concrete resolution step?
3. **Dependency completeness:** Every component has incoming AND outgoing deps listed?
4. **Checklist executability:** Every validation item is a runnable action?

Fix issues inline.

```bash
grep 'dev.*test.*staging.*prod' specs/_shared/DEPS_*.md
grep -c 'HARD BLOCKER\|SOFT BLOCKER\|ADVISORY' specs/_shared/DEPS_*.md
```

## When to Use

- Multi-environment deployment is planned
- FIP architecture defines multiple components that depend on each other
- User says "dependency", "依赖", "environment order", "promotion", "blocker"
- User wants deployment safety rules

Skip for single-environment projects.

## Core Pattern

### Pre-Flight

First, check if infrastructure dependency rules already exist:
```bash
ls specs/_shared/DEPS_*.md 2>/dev/null
```
If found: "Existing dependency rules found. I'll update with any new components or environments."

Then read FIP and Task List. "I see [N] components deployed across [M] environments. I'll define the deployment order, blockers, and validation rules."

### State Machine

```
LOAD FIP/TASK LIST → HEADER → ENVIRONMENT PROMOTION
  → COMPONENT DEPENDENCY MATRIX
  → DEPLOYMENT BLOCKERS (hard/soft)
  → NAMING & TAGGING DEPENDENCIES
  → VALIDATION CHECKLISTS → COMMON PATTERNS
```

### Key Sections

**Environment Promotion**: "Deploy order is dev → test → staging → prod. What isolation rules apply? Examples: separate AWS accounts per env, dedicated VPCs, no cross-env IAM."

Environment isolation rules (6 standard rules): separate accounts/subnets, no cross-env IAM, env-specific config, independent state files, env-tagged resources, gated promotion.

**Component Dependency Matrix**: Table: Component A depends on Component B. "What must exist before each component can be deployed?" Example: ECS Service depends on ALB + ECS Cluster + ECR.

**Deployment Blockers**:
- 🔴 HARD BLOCKER: "Cannot deploy until resolved" — missing dependency, failed health check
- 🟡 SOFT BLOCKER: "Can deploy with documented exception" — unoptimized config, missing non-critical tag
- 🟢 ADVISORY: "Best practice, address next iteration" — cost optimization, log retention tuning

"Which blockers are hard gates in your pipeline? Which can be waived?"

**Naming & Tagging Dependencies**: Reference Template 05. "All resources follow naming rules from spec-naming. Tags must include: Environment, Project, CostCenter, ManagedBy, Owner."

**Validation Checklists**: Pre-deploy (6 checks), post-deploy (6 checks), environment readiness (per env), rollback. "I'll draft checklists for each gate. Adjust for your pipeline."

**Common Patterns**: New service onboarding, database migration, multi-region deployment. "Which patterns apply to your project? I'll document the sequence for each."

### Format Rules

| Rule | Check |
|------|-------|
| Blocker severity | Only 🔴 HARD / 🟡 SOFT / 🟢 ADVISORY |
| Environment order | dev → test → staging → prod (never skip) |
| Dependency matrix | Complete — every component has incoming/outgoing deps listed |
| Checklists | Runnable items, not vague aspirations |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Allowing prod before staging | Prod must be last — enforce in pipeline |
| Missing rollback dependencies | Rollback order is inverse of deploy order |
| Soft blockers accumulating | Track soft blocker count — if >3, block deploy |
| Forgetting cross-region dependencies | Multi-region needs its own dependency matrix |
| Checklists without owners | Every check item needs a responsible role |

## Completion

1. Remove INSTRUCTION comments
2. Set status to "Implemented" (when enforced in pipelines)
3. "Dependency rules complete. These rules should be encoded in your CI/CD pipeline as gates. Update when new components or environments are added."
