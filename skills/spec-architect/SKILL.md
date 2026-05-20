---
name: spec-architect
description: Use when the user mentions "FIP", "架构设计", "architecture design", "detailed design", "技术方案", or needs Mermaid diagrams, component specs, and phased implementation planning before coding
---

# Spec Coding: Feature Implementation Plan

## Overview

**Announce at start:** "I'm using the spec-architect skill to design the architecture."

**REQUIRED BACKGROUND:** You MUST understand spec-gap and spec-require — the GAP analysis provides context and the Requirements document provides the FR- IDs, NFRs, and goals that drive architecture design.

Guide the user through filling the 03_FIP_Template — the bridge between "what" (requirements) and "how" (tasks). Design architecture with Mermaid diagrams, detailed component specs, security review, and phased implementation plan. Read the bundled template: `./template.md` when you need exact placeholder formats.

**Output location**: Save to `specs/[PROJECT_NAME]/FIP_[PROJECT_NAME].md` — same directory as GAP and REQ.

Core invariant: every FR- ID from Requirements must map to a design decision or component in FIP. No requirement left unimplemented.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load Requirements context and extract all FR- IDs, NFRs, goals
2. [ ] Fill header (project name, issue, branch, author, reviewers)
3. [ ] Executive Summary + Key Technical Decisions table
4. [ ] Section 1.1: System Architecture (Mermaid graph TB)
5. [ ] Section 1.2: Component Architecture (ASCII diagram)
6. [ ] Section 1.3: Data Flow (Mermaid sequence with alt/else)
7. [ ] Section 1.4: API Design (REST endpoint table)
8. [ ] Section 2: Detailed Design per component (class diagram, config YAML, error handling)
9. [ ] Section 3: Security Design (auth, data protection, secrets, checklist)
10. [ ] Section 4: Performance Design (targets, caching, optimization)
11. [ ] Section 5: Risk Assessment (RISK-001+ with mitigation + contingency)
12. [ ] Section 6: Implementation Plan (3 phases with T-IDs + dependency graph)
13. [ ] Section 7: Testing Strategy (unit, integration, E2E, performance + coverage matrix)
14. [ ] Section 8: Monitoring & Observability (RED/USE metrics, alerts, dashboard)
15. [ ] Section 9: Dependencies (internal + external)
16. [ ] Section 10: Rollout Plan (4-phase with rollback + feature flags)
17. [ ] Self-Review (see below)
18. [ ] Verify every FR- maps to design + T- ID
19. [ ] Generate FIP → Task List handoff

<HARD-GATE>
Every FR- ID must map to a design decision or component. Every diagram section is required — skip none.

No exceptions:
- Don't skip Mermaid diagrams because "the text is clear enough"
- Don't defer a component's detailed design to "implementation phase"
- Don't leave the security checklist with ❌ items that have no plan
- Don't generate T-IDs without mapping them back to FR- IDs
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

After writing the document:

1. **Diagram audit:** Every Mermaid block renders correctly? All nodes connected?
2. **FR- → T-ID traceability:** Every FR- has a T-ID? Run the traceability table.
3. **Security checklist:** All 12 items marked ✅/❌/🟡 with notes?
4. **Risk contingency:** Every RISK- has both mitigation AND contingency plan?
5. **Critical path:** Identified and duration computed with 20% buffer?

Fix issues inline before generating the handoff.

Run these verification commands:
```bash
grep -c '```mermaid' specs/<project>/FIP_*.md        # diagram count (should be 4+)
grep -c 'RISK-' specs/<project>/FIP_*.md              # risk count (should be 5+)
grep -c 'T-' specs/<project>/FIP_*.md                 # task ID count
```

## When to Use

```
Are requirements approved (spec-require complete)?
  ├─ Yes → Use this skill
  └─ No → "FIP needs requirements as input. Run spec-require first."

Is this a complex multi-component system?
  ├─ Yes → This is the right template
  └─ No → Could skip to spec-tasklist, but FIP still adds value for review
```

- Requirements document exists with FR- IDs
- User says "architecture", "design", "FIP", "技术方案", "架构", "详细设计"
- User needs Mermaid diagrams for design review
- User needs to assess risks before implementation

Do NOT use when:
- Requirements not defined → run spec-require first
- Task is a single trivial change with no architectural impact
- FIP already approved and in implementation → suggest spec-tasklist

## Anti-Pattern: "The Architecture Is Too Complex For A Diagram"

When the architecture spans many services, the instinct is to skip diagrams because "no diagram can capture everything." This is exactly when diagrams are most valuable — they expose hidden coupling and unclear boundaries that prose hides. If you can't draw it, you don't understand it. For complex systems, use multiple diagrams at different zoom levels rather than a single omni-diagram.

## Core Pattern

### Pre-Flight: Load Requirements Context

Before designing, find the Requirements document. It should be in the same project directory:

```bash
ls specs/[PROJECT_NAME]/REQ_*.md 2>/dev/null
```

Also load the GAP document from the same directory for context:
```bash
ls specs/[PROJECT_NAME]/GAP_*.md 2>/dev/null
```

Extract:
1. All FR- IDs with descriptions and priorities
2. Architecture Decision (selected approach)
3. Goals table (GOAL-001 through GOAL-012)
4. Non-functional requirements (performance numbers, availability targets)
5. AWS services table, Terraform structure
6. Integration points (external services, API Gateway)

Share the design scope before starting: "Found [N] FR- requirements across [M] components. I'll design [M] detailed component specs. Ready?"

### State Machine

```
LOAD REQ → HEADER → EXECUTIVE SUMMARY + KEY DECISIONS
  → SECTION 1 (architecture: system diagram, component layout, data flow, API design)
  → SECTION 2 (detailed design per component: class diagram, config, error handling)
  → SECTION 3 (security design) → SECTION 4 (performance design)
  → SECTION 5 (risk assessment, RISK-001+) → SECTION 6 (implementation plan, 3 phases)
  → SECTION 7 (testing strategy) → SECTION 8 (monitoring & observability)
  → SECTION 9 (dependencies) → SECTION 10 (rollout plan)
  → REVIEW → HANDOFF
```

### Header Phase

Pull from Requirements document:
1. **Document ID**: `FIP_[PROJECT_NAME]`
2. **Issue, Branch**: Copy from REQ
3. **Author**: Ask
4. **Reviewers**: Ask (at least 2)

### Section-by-Section Guidance

**Executive Summary:**

Write the one-paragraph overview using the template's 4-sentence structure. Pull the problem statement from REQ's Problem Statement. "I'll draft the overview. Adjust anything."

Key Technical Decisions table — extract from REQ's Architecture Decision section. Add any new decisions that emerged during design. "Here are the decisions I see from requirements. Any additions?"

Risk Assessment Summary — preview of Section 5. Top 5 risks only. "I'll list the most obvious risks now, then we'll do a thorough analysis in Section 5."

**Section 1: Architecture Design (the core):**

Four sub-sections, all diagram-heavy:

**1.1 System Architecture (Mermaid graph TB):**
- Draft a Mermaid `graph TB` with subgraphs: Client Layer, Network Layer, Compute Layer, Data Layer, External Services
- Pull component names from REQ Section 1 (Functional Requirements)
- "I'll draft the system architecture diagram based on the components defined in requirements. Review the connections."
- Use Mermaid styling: `style` directives with color fills

**1.2 Component Architecture (ASCII):**
- Internal module structure in ASCII boxes
- "What are the internal modules within the system boundary? I'll lay them out."

**1.3 Data Flow (Mermaid sequence):**
- Primary use case flow with alt/else for error path
- "What's the main happy-path request flow? What's the first error path to document?"
- Number the steps for traceability

**1.4 API Design:**
- Fill the REST endpoint table from REQ's integration requirements
- "I'll extract endpoints from the requirements. Which are missing?"
- For complex APIs, add JSON schema sub-sections

**Section 2: Detailed Design (per component):**

For each component from REQ Section 1:

1. **Class/Module Diagram** (Mermaid classDiagram):
   - "What are the key classes/interfaces? Attributes? Methods?"
   - "I'll draft a class diagram. Focus on public API surface, not internals."

2. **Configuration** (YAML):
   - "What config parameters does this component need? Valid ranges? Sensible defaults?"
   - Never invent values — ask for every field

3. **Error Handling** (table):
   - Error codes, recovery actions, escalation paths
   - "What errors can this component produce? How should each be handled?"
   - "I'll draft the error handling pattern: retry strategy, fallback, logging."

For stateful components, add a state diagram (Mermaid stateDiagram-v2).

**Section 3: Security Design:**

Three mandatory sub-sections:

- **Authentication & Authorization**: Pull from REQ security NFRs. Role definitions table.
- **Data Protection**: Encryption standards, PII handling, retention.
- **Secret Management**: Store, rotation, access, audit.

Security checklist (12 items) — "I'll mark what's addressed based on the design. Review each item."

**Section 4: Performance Design:**

Pull specific numbers from REQ Section 2.1. "I have P99 < [X]ms from requirements."

Caching strategy — "What data benefits from caching? TTL values? Invalidation approach?"
Optimization patterns — connection pooling, batching, async, pagination, compression.

**Section 5: Risk Assessment:**

RISK-001 through RISK-N. Each risk has: Description, Impact, Probability, Severity, Mitigation, Contingency, Owner, Status.

"I'll seed the first 5-7 risks based on the GAP analysis and requirements. Review each and add what I missed."

Reference Template 06 (Failure Patterns) for known failure modes in this domain.

**Section 6: Implementation Plan:**

Three phases with T-IDs:

- **Phase 1: Foundation** — infra setup, scaffolding (T-101+)
- **Phase 2: Core Feature** — main implementation (T-201+)
- **Phase 3: Testing & Deploy** — hardening, rollout (T-301+)

"I'll draft tasks from the requirements and components. For each: estimate effort, identify dependencies."

Then the Mermaid dependency graph and effort estimation summary.

Critical path identification: "The longest chain of dependent tasks is... This determines minimum project duration."

**Section 7: Testing Strategy:**

Four test types from REQ Section 6:
- Unit tests, Integration tests, E2E tests, Performance tests
- Fill coverage matrix per component
- "Based on the 80% coverage requirement, I'll draft targets. Adjust per component."

**Section 8: Monitoring & Observability:**

RED metrics (Rate, Errors, Duration) + USE metrics (Utilization, Saturation, Errors) + Business metrics.

Alerting rules with severity, channel, response time. "What's your alerting stack? PagerDuty? Slack?"

Dashboard wireframe — ASCII layout showing widget rows.

**Section 9: Dependencies:**

Internal dependencies (code, schema, library, infra, pipeline) with paths.
External dependencies (SDK, framework, API, driver) with versions and fallbacks.

Pull from REQ Section 8.

**Section 10: Rollout Plan:**

Four-phase rollout (dev → staging → canary → full prod) with entry criteria and validation.
Rollback strategy with triggers, actions, execution time, data impact.
Feature flags if applicable.

## Diagram Generation (Auto-Draft)

For each diagram type, generate a draft, then ask user to correct:

| Diagram | Type | Key Input |
|---------|------|-----------|
| System Architecture | Mermaid graph TB | Components from REQ Section 1 |
| Component Layout | ASCII boxes | Internal module names |
| Data Flow | Mermaid sequence | Primary use case flow |
| Class Diagram | Mermaid classDiagram | Key interfaces and classes |
| State Diagram | Mermaid stateDiagram-v2 | State transitions (if stateful) |
| Dependency Graph | Mermaid graph LR | Task dependencies from Phase tables |

Always ask: "Does this match your understanding? What connections am I missing?"

## Format Rules (Auto-Enforce)

| Rule | Check |
|------|-------|
| T- ID format | `T-{phase}{sequence}` (T-101, T-201, etc.), sequential |
| Risk ID format | `RISK-NNN` (zero-padded, sequential) |
| Mermaid syntax | Valid graph/sequence/class/state diagram syntax |
| API table | Method, Path, Description, Auth, Idempotent columns |
| All 4 test types | Unit, Integration, E2E, Performance covered |
| Security checklist | All 12 items addressed (✅/❌/🟡) |
| Rollout | All 4 environments (dev/test/staging/prod) |
| Error codes | Uppercase, underscore-separated |

## Traceability (Auto-Track)

```
## Requirements → FIP Traceability

| FR- ID | Description | → FIP Section | → T- ID |
|--------|-------------|---------------|---------|
| FR-1.1.1 | ALB with HTTPS | Section 2.1 ALB Design | T-101 |
| FR-1.2.1 | ECS Cluster | Section 2.2 ECS Design | T-103 |
...

Unmapped FR- IDs: [list any that lack design coverage]
```

At the end, verify every FR- maps to a design section and a task.

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Skipping Mermaid diagrams | Diagrams catch misunderstandings text can't |
| Vague error handling ("retry on failure") | Specify: exponential backoff, max 3 retries, circuit breaker after 5 failures |
| Risk without contingency | Every risk needs: "if it happens despite mitigation, we do X" |
| Copying tasks from requirements directly | FIP tasks are implementation tasks (T-101), not requirements (FR-1.1.1) |
| Missing the critical path | Always compute the longest dependency chain |
| API design without idempotency | Mark each endpoint: Yes (safe to retry) or No |
| Dashboard without alert thresholds | Every metric needs: "alert when > X for Y minutes" |
| Rollout without rollback | For every rollout phase: "how do we undo this?" |

## Handoff to Task List (Template 04)

At completion, output a structured handoff:

```
## FIP → Task List Handoff

| T- ID | Description | Phase | Effort | Dependencies | → Task List Phase |
|-------|-------------|-------|--------|--------------|-------------------|
| T-101 | [description] | Phase 1 | 2d | None | Phase 1 |
| T-102 | [description] | Phase 1 | 1d | T-101 | Phase 1 |
...

Total: [N] tasks across [M] phases.
Critical path: T-101 → T-102 → ... → T-304 ([X] days).
Estimated timeline: [START] to [END] ([Y] weeks calendar).
```

## Completion

1. Remove all `<!-- INSTRUCTION: ... -->` comments
2. Set document status to "Under Review"
3. Verify every FR- maps to design + task
4. Verify security checklist complete
5. Output the FIP → Task List handoff
6. "Architecture complete. Next: run `/spec-tasklist` to break these phases into granular, assignable tasks."
