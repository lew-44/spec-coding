---
name: spec-require
description: Use when the user mentions "requirements", "需求文档", "FR-", "functional requirements", "specification", or needs measurable acceptance criteria for infrastructure components
---

# Spec Coding: Requirements Specification

## Overview

**Announce at start:** "I'm using the spec-require skill to define requirements."

**REQUIRED BACKGROUND:** You MUST understand spec-gap — the GAP document provides the gaps, severity ratings, and selected architecture that drive requirements definition.

Guide the user through filling the 02_Requirements_Template. Convert every gap from the GAP analysis into measurable, traceable requirements with FR-X.Y.Z IDs. Read the bundled template: `./template.md` when you need exact placeholder formats.

**Output location**: Save to `specs/[PROJECT_NAME]/REQ_[PROJECT_NAME].md` — same directory as the GAP document.

Core invariant: every GAP `❌` must map to at least one FR- ID. No gap left unaddressed.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load GAP context and extract all ❌ gaps
2. [ ] Fill header (project name, issue, branch — pull from GAP)
3. [ ] Executive Summary (problem statement, solution overview, architecture decision)
4. [ ] Goals table (GOAL-001 through GOAL-012 from GAP gaps)
5. [ ] Success Criteria table (current → target → measurement)
6. [ ] Section 1: Functional Requirements (FR-X.Y.Z per component)
7. [ ] Section 2: Non-Functional Requirements (perf, availability, security, scaling, observability, deploy)
8. [ ] Section 3: Infrastructure Requirements (AWS services, Terraform, containers)
9. [ ] Section 4: Integration Requirements (external services, API gateway)
10. [ ] Section 5: Deployment Requirements (4-phase rollout)
11. [ ] Section 6: Testing Requirements (IVT, multi-env, performance)
12. [ ] Section 7: Documentation Requirements (technical + operational)
13. [ ] Section 8: Dependencies (external + internal)
14. [ ] Section 9: Acceptance Criteria Summary (per-environment checklist)
15. [ ] Self-Review (see below)
16. [ ] Verify every GAP ❌ maps to ≥1 FR- ID
17. [ ] Generate Requirements → FIP handoff

<HARD-GATE>
Every ❌ gap from GAP must map to at least one FR- ID. No gap left unaddressed.

No exceptions:
- Don't skip a gap because "it's covered implicitly" — explicit FR- ID or it doesn't count
- Don't defer gap coverage to "later phases" without a FR- ID tracking it
- Don't mark a gap as addressed without acceptance criteria checkboxes
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

After writing the document:

1. **FR- coverage:** Every ❌ in GAP → ≥1 FR- ID? Run the traceability table to verify.
2. **YAML validity:** All YAML blocks parse correctly? No placeholder values remaining?
3. **Multi-env completeness:** Every configurable parameter has dev/test/staging/prod values?
4. **NFR precision:** Every NFR has a number (ms, %, req/s)? "Should be fast" is not a spec.
5. **Acceptance criteria:** Every FR- has at least 3 testable criteria with - [ ] checkboxes?

Fix issues inline before generating the handoff.

Run these verification commands:
```bash
grep -c 'FR-' specs/<project>/REQ_*.md
grep -n 'PLACEHOLDER\|TBD\|TODO' specs/<project>/REQ_*.md
grep -c '\- \[ \]' specs/<project>/REQ_*.md
```

## When to Use

```
Is there a completed GAP document?
  ├─ Yes → Use this skill
  └─ No → Suggest running spec-gap first, but proceed if user insists

Does the user need measurable requirements?
  ├─ Yes → Use this skill
  └─ No → This is the wrong template
```

- GAP analysis is complete (filled-gap-analysis.md exists)
- User says "requirements", "FR", "需求", "规格", "spec"
- User wants to define what the system must do
- User references Template 02

Do NOT use when:
- No GAP analysis exists and user can't describe current state → run spec-gap first
- Requirements document already complete → suggest spec-architect

## Anti-Pattern: "The GAP Already Tells Us What We Need"

The GAP analysis identifies what's missing. Requirements are different: they specify exactly what "done" looks like with measurable numbers. A team that skips from GAP to architecture builds to vague targets ("we need monitoring") instead of testable specs ("P99 latency alert when >500ms for 5 minutes"). Every gap must become at least one requirement with a number in it.

## Core Pattern

### Pre-Flight: Load GAP Context

Before touching the requirements template, find the GAP document. It should be in the same project directory:

```bash
ls specs/[PROJECT_NAME]/GAP_*.md 2>/dev/null
```

If not found: "GAP document not found in specs/[PROJECT_NAME]/. Run spec-gap first, or tell me where it is."

Extract from GAP:
1. Project name, issue number, branch
2. All `❌` gaps (these become FR- IDs)
3. Selected architecture option
4. Key components from Section 1 (Current Baseline)
5. Success criteria from GAP Section 8

Share the mapping plan before writing: "Found [N] gaps in GAP. These will become [N]+ FR- requirements across [M] components. Ready to start?"

### ID System (FR-X.Y.Z)

```
FR-{component}.{subcomponent}.{feature}

X = Component (1=ALB, 2=ECS, 3=API Gateway, 4=Deployment, 5=Database, 6=Multi-Env)
Y = Sub-component within the component
Z = Individual feature within sub-component
```

Auto-assign IDs as requirements are defined. Keep a running index:

```
FR-1.1.1 ALB with HTTPS Termination
FR-1.1.2 HTTP to HTTPS Redirect
FR-1.2.1 ECS Cluster (Multi-Environment)
FR-1.2.2 Task Definition Template
...
```

### State Machine

```
LOAD GAP → HEADER → EXECUTIVE SUMMARY (problem + solution + goals + success criteria)
  → SECTION 1 (functional requirements per component)
  → SECTION 2 (non-functional: perf, availability, security, scaling, observability, deploy)
  → SECTION 3 (infra: AWS services, Terraform, containers)
  → SECTION 4 (integration) → SECTION 5 (deployment phases)
  → SECTION 6 (testing) → SECTION 7 (documentation)
  → SECTION 8 (dependencies) → SECTION 9 (acceptance criteria summary)
  → VALIDATE COVERAGE → HANDOFF
```

### Header Phase

Pull from GAP document where possible:

1. **Document ID**: `REQ_[PROJECT_NAME]` (same project name as GAP)
2. **Issue, Branch**: Copy from GAP
3. **Dependencies**: Copy from GAP, add any new ones

### Section-by-Section Guidance

**Executive Summary:**

Problem Statement → pull Current State / Target State from GAP Executive Summary gaps.
Solution Overview → pull selected option components from GAP.
Architecture Decision → copy selected option from GAP, mark `✅ SELECTED`.
Architecture Flow → draft ASCII diagram from GAP's target architecture.
Goals table → generate GOAL-001 through GOAL-012 from GAP gaps and success criteria. Each goal gets a priority (🔴CRITICAL / 🟡HIGH / 🟢MEDIUM). "I'll draft 10-12 goals based on the GAP. Adjust, add, or remove any."

Success Criteria table → "For each metric, what's the current state, target state, and how will you measure it?"

**Section 1: Functional Requirements (the core):**

For each component identified in GAP:

1. Name the component (e.g., "1.1 Application Load Balancer Infrastructure")
2. List candidate FR- IDs based on gaps for that component
3. For each FR- ID:
   - Write 1-2 paragraph description
   - Draft 4-6 acceptance criteria with `- [ ]` checkboxes
   - If infrastructure: draft YAML config block
   - If multi-environment: draft per-environment values table
   - Ask: "Does this cover what you need? Missing any criteria?"

YAML config blocks — fill from user answers, never invent values:

```yaml
component: [ask: "What type? (alb/ecs/api_gateway/etc)"]
name: [ask: "Resource name prefix?"]
scheme: [ask: "internet-facing or internal?"]
```

Multi-environment tables — ask for each column:

```
"Per-environment values for [parameter]:
 dev: [min/cheapest reasonable value]
 test: [slightly larger than dev?]
 staging: [prod-like?]
 prod: [full production value]"
```

Component template (repeat for each):

```
1.N [Component Name]
  FR-1.N.1: [Feature 1]
  FR-1.N.2: [Feature 2]
  FR-1.N.3: [Feature 3]
  FR-1.N.4: [Feature 4]
```

**Section 2: Non-Functional Requirements:**

For each NFR category, ask for specific numbers, not vague descriptions:

- Performance: "What's the P99 latency target in ms? P95? Throughput in RPS?"
- Availability: "Target SLA %? RTO? RPO? Multi-AZ?"
- Security: Confirm TLS, least-privilege, encryption, secrets rotation
- Scalability: Auto-scaling metrics, thresholds, cooldown
- Observability: Log format (structured JSON?), retention days, alarm thresholds
- Deployment: Pipeline stages, approval gates

Never fill "reasonable defaults" — ask for every threshold.

**Section 3: Infrastructure Requirements:**

AWS Services table — "Which services from the architecture? I'll list what the GAP mentions."
Terraform structure — "What's the module directory layout? I'll draft a tree."
Container image — "Base image? Build strategy? ECR lifecycle policy?"

**Section 4: Integration Requirements:**

External services table — "What external services does this system talk to? Protocol? Auth method?"
API Gateway — "REST or HTTP API? Regional or Edge? Auth type? Rate limits?"

**Section 5: Deployment Requirements:**

Four-phase deployment (dev → test → staging → prod). For each phase:
- "What must be true before starting? (entry criteria)"
- "What specific actions? (I'll draft 4-6 based on the components)"
- "What must be true to call this phase done? (exit criteria)"

**Section 6: Testing Requirements:**

Infrastructure validation tests (IVT-001 through IVT-00N) — "What must be verified after each terraform apply?"
Multi-environment testing — parity checks
Performance testing — scenarios with thresholds

**Section 7: Documentation Requirements:**

Two categories: Technical (ADR, Terraform README, API spec) and Operational (runbook, incident guide, rollback procedure). "What docs does your team require?"

**Section 8: Dependencies:**

Pull from GAP Section 9. Add any new dependencies discovered during requirements.

**Section 9: Acceptance Criteria Summary:**

Consolidate all `- [ ]` checkboxes from across the document into per-environment checklists. This is the sign-off sheet — ask: "Any final criteria before we lock this?"

## Format Rules (Auto-Enforce)

| Rule | Check |
|------|-------|
| FR- ID format | `FR-X.Y.Z` (X=component, Y=sub, Z=feature), sequential within sub |
| Goal ID format | `GOAL-NNN` (zero-padded, sequential) |
| Severity | `🔴 CRITICAL`, `🟡 HIGH`, `🟢 MEDIUM` only |
| YAML blocks | Valid YAML syntax, no placeholder values |
| Checklists | `- [ ]` format, each criterion one line |
| Multi-env tables | All 4 environments (dev/test/staging/prod) present |
| Environment parity | dev=test=staging=prod structure matches |

## Traceability (Auto-Track)

Maintain a running traceability map between GAP and Requirements:

```
## GAP → Requirements Traceability

| GAP Gap | Severity | → FR- ID | Status |
|---------|----------|----------|--------|
| No ALB with HTTPS | 🔴 CRITICAL | FR-1.1.1 | Defined |
| No ECS cluster | 🔴 CRITICAL | FR-1.2.1 | Defined |
| No container registry | 🔴 CRITICAL | FR-1.4.1 | Defined |
...
```

At the end, verify: every `❌` in GAP maps to at least one FR- ID. Flag any unmapped gaps.

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Copying GAP content verbatim | Requirements add precision — numbers, thresholds, configs |
| Vague NFRs ("should be fast") | Ask for specific numbers: "P99 under 200ms" |
| Skipping YAML config blocks | Every infra FR needs a config spec |
| Missing multi-env tables | Every configurable parameter needs per-env values |
| FR- IDs not sequential | Re-number if sections are reordered |
| Forgetting to link back to GAP | Every FR- should trace to a GAP gap |
| Acceptance criteria that can't be tested | "System is secure" → rewrite as "Security group allows only port 443 from ALB SG" |

## Handoff to FIP (Template 03)

At completion, output a summary that spec-architect can consume:

```
## Requirements → FIP Handoff

| FR- ID | Description | Priority | → FIP Component |
|--------|-------------|----------|-----------------|
| FR-1.1.1 | ALB with HTTPS Termination | 🔴 CRITICAL | Section 2.1 ALB Design |
| FR-1.2.1 | ECS Cluster Multi-Environment | 🔴 CRITICAL | Section 2.2 ECS Design |
| FR-1.2.4 | Auto-Scaling Configuration | 🔴 CRITICAL | Section 2.2.4 Scaling |
...

Total: [N] functional requirements across [M] components.
Non-functional: [N] performance, [N] availability, [N] security thresholds defined.
```

## Completion

When all sections are filled and confirmed:

1. Remove all `<!-- INSTRUCTION: ... -->` comments
2. Remove PROGRESS tracking comment
3. Set document status to "Requirements Review"
4. Verify every GAP `❌` maps to ≥1 FR- ID
5. Output the Requirements → FIP handoff summary
6. "Requirements complete. Next: run `/spec-architect` to design the architecture that satisfies these requirements."
