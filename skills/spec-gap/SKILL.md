---
name: spec-gap
description: Use when the user mentions "GAP analysis", "差距分析", "现状分析", "baseline assessment", or needs to compare current vs target infrastructure state before defining requirements
---

# Spec Coding: GAP Analysis

## Overview

**Announce at start:** "I'm using the spec-gap skill to guide GAP analysis."

Guide the user through filling the 01_GAP_Analysis_Template section by section. Ask one question at a time. Never fill business decisions — always ask. Read the bundled template: `./template.md` when you need exact placeholder formats.

**Output location**: Save to `specs/[PROJECT_NAME]/GAP_[PROJECT_NAME].md`. Create `specs/[PROJECT_NAME]/` if needed. This directory will hold all 4 pipeline documents for this project.

Core invariant: every `[PLACEHOLDER]` must be replaced with user-confirmed content or left as placeholder. Never fill speculative content.

## Checklist

You MUST create a TodoWrite task for each item below and complete them in order:

1. [ ] Check for existing GAP document (resume if found)
2. [ ] Fill header (project name, issue, branch, dependencies)
3. [ ] Executive Summary (baseline, key findings, critical gap, options)
4. [ ] Section 0: Architecture Comparison (ASCII/Mermaid diagrams)
5. [ ] Section 1: Current Architecture Baseline (per component)
6. [ ] Section 2: Implementation Analysis (comparative + gaps)
7. [ ] Section 3: Infrastructure GAP Analysis (cross-cutting)
8. [ ] Section 4: Implementation GAP Analysis (toolchain)
9. [ ] Section 5: Migration Path (phased steps)
10. [ ] Section 6: Risk Assessment (per risk with mitigation)
11. [ ] Section 7: Recommendations (selected approach, rationale)
12. [ ] Section 8: Success Criteria (per category)
13. [ ] Section 9: Dependencies (external + internal)
14. [ ] Section 10: Next Steps (immediate/short/long-term)
15. [ ] Self-Review (see below)
16. [ ] Generate GAP → Requirements handoff

## The Iron Law

<HARD-GATE>
Never invent business decisions. Ask or leave [PLACEHOLDER].

The baseline test proved this: without this law, agents invent region names,
instance types, port numbers, and technology choices without a single question.
A GAP document with invented details is worse than an empty template — it looks
complete but contains unverified assumptions that propagate through the entire
pipeline (REQ → FIP → Task List).

Violating the letter of this rule is violating the spirit of this rule.

No exceptions:
- Don't fill "reasonable defaults" — the user's actual default may differ
- Don't infer from "common patterns" — this specific project may be different
- Don't fill #TBD in metadata — ask for the issue number
- Don't leave "None identified yet" for dependencies — ask if dependencies exist

| Excuse | Reality |
|--------|---------|
| "I know the right answer" | You have zero domain knowledge about this specific project. Ask. |
| "They can fix it in review" | Review catches ~60% of errors. Prevention catches 100%. |
| "It's faster to fill and fix" | One wrong assumption in GAP ripples through 3 downstream docs. |
| "The template needs content" | A PLACEHOLDER is honest. Fake content is a landmine. |
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

After writing the document, run this check before generating the handoff:

1. **Placeholder scan:** Any [PLACEHOLDER], TBD, TODO remaining? Fill or flag them.
2. **Consistency check:** Do the Executive Summary, gap severities, and migration path contradict each other?
3. **Completeness check:** Any section marked as empty or skipped that should have content?
4. **Reference check:** Are Naming Rules (05) and Failure Patterns (06) linked if applicable?
5. **Severity calibration:** More than 60% of gaps rated CRITICAL? Re-calibrate — the signal is diluted.

Fix issues inline. No need to re-review — just fix and move on.

Run these verification commands:
```bash
grep -n 'PLACEHOLDER\|TBD\|TODO' specs/<project>/GAP_*.md
grep -c '🔴 CRITICAL' specs/<project>/GAP_*.md       # alert if >60% of gaps
grep -c '✅\|❌' specs/<project>/GAP_*.md
```

## When to Use

```
Is this a new infrastructure project?
  ├─ Yes → Use this skill
  └─ No → Is there an existing system to baseline?
            ├─ Yes → Use this skill
            └─ No → Skip, go to spec-require
```

- Starting a new Spec Coding pipeline (first template)
- User says "gap", "baseline", "GAP", "现状", "差距", "对标"
- User references Issue/Requirement that needs infrastructure assessment
- User wants to compare current vs target architecture

Do NOT use when:
- GAP document already exists and is complete → suggest spec-require
- The ask is a 5-minute fix with no infrastructure change
- User explicitly says they don't need baseline analysis

## Anti-Pattern: "The Architecture Is Obvious"

When the solution seems clear from the start, the instinct is to skip the baseline and jump to the design. This is where unexamined assumptions cause the most rework. The GAP analysis forces you to prove what exists before proposing what changes. A "simple migration" that skips baseline assessment discovers mid-implementation that the existing system has undocumented dependencies, manual processes, or configuration drift.

**Counter:** Even if the target architecture is obvious, the current baseline never is. Document it before you design over it.

## Baseline Failures This Skill Prevents

Without this skill, agents filling the GAP template naturally make these errors
(verified via controlled baseline test, 2026-05-20):

| Failure | Baseline Behavior | Skill Correction |
|---------|------------------|------------------|
| Inventing specifics | Filled region `ap-southeast-1`, instance `t3.xlarge`, port `8080` without asking | Ask: "Which region? What's your current instance type?" |
| Zero clarifying questions | Produced 1,088-line document with 0 questions asked | Section loop: summarize → ask → fill → confirm |
| Severity inflation | 15 of 20 gap blocks rated CRITICAL | Challenge: "Is this really CRITICAL or can it wait?" |
| Perfunctory alternatives | Option A dismissed in one line, no real trade study | Explicitly ask: "Were other approaches seriously considered?" |
| Forged metadata | Issue `#TBD`, Branch `TBD`, Dependencies "None identified yet" | Block: "I need the issue number and branch before we start." |
| Single-pass fill | Entire document written at once, no confirmation checkpoints | Enforce section-by-section with PROGRESS tracking |
| No handoff to next skill | No GAP→Requirements traceability table | Auto-generate handoff at completion |
| Cross-reference silence | No links to Naming Rules (05) or Failure Patterns (06) | Prompt: "Should we reference Template 05/06 for naming/failures?" |

## Red Flags — STOP and Ask

- Writing a detail the user hasn't confirmed
- Filling more than one section without confirmation
- Using `#TBD` or `TBD` in metadata fields
- More than 60% of gaps rated CRITICAL
- Option A having "Not Selected" without asking if it was real
- PROGRESS comment missing after completing a section

**Any of these mean: Stop. Ask the user. Get confirmation. Then continue.**

## Core Pattern

### State Machine

```
CHECK existing → HEADER → EXECUTIVE SUMMARY → SECTION 0 (diagrams)
  → SECTION 1 (current baseline) → SECTION 2 (option analysis)
  → SECTION 3 (infra gaps) → SECTION 4 (implementation gaps)
  → SECTION 5 (migration path) → SECTION 6 (risk) → SECTION 7 (recommendation)
  → SECTION 8 (success criteria) → SECTION 9 (dependencies) → SECTION 10 (next steps)
  → REVIEW
```

### First Action: Check for Existing Document

Before anything else, search for an existing GAP file:

```bash
ls specs/*/GAP_*.md 2>/dev/null
```

If found: "Found existing GAP at [path]. Resume from where we left off?"
If not found: "Starting new GAP analysis. What's the project name? I'll create `specs/<project>/`."

If found: "Found existing GAP document at [path]. Resume from section [last completed]?"
If not found: proceed to header.

### Header Phase

Ask these questions and fill the header:

1. **Project name** (short, for Document ID: `GAP_[PROJECT_NAME]`)
2. **Issue number and title** (e.g., "#1880 - ALB + Fargate Infrastructure")
3. **Branch name** for implementation
4. **Dependencies** (other issues/PRs this depends on)

After filling header: "Header done. Ready for Executive Summary — this is the most important section. It must be readable in under 2 minutes by a tech lead. Continue?"

### Section-by-Section Guidance

For each section, follow this loop:

1. **Read** the template section from `./template.md` to understand what's needed
2. **Summarize** the section's purpose in one sentence
3. **Ask** the minimum questions needed (1-3 per section component)
4. **Fill** only the answers the user provides
5. **Confirm** before moving to next section

### Key Questions Per Section

**Executive Summary:**
- What capability areas matter for this project? (compute, networking, deployment, observability, security, IaC)
- Rate each: 0-100% ready. Use emoji: 🟢(80+) 🟡(20-79) 🔴(0-19)
- What EXISTS that can be leveraged? (✅ items)
- What is MISSING that must be built? (❌ items)
- What's the ONE critical gap?
- Are there multiple approaches? If so, which is selected?

**Section 0 (Architecture Comparison):**
- Can you describe the current architecture in 3-5 components?
- Draw ASCII boxes for current state
- For each option: draw proposed architecture
- "I'll draft the diagram based on your description. Review and adjust."

**Section 1 (Current Baseline):**
- Break system into components (ALB, ECS, VPC, IAM, CI/CD, etc.)
- For each component: what EXISTS with actual file paths
- For each component: what is MISSING
- Assign severity to each gap: 🔴CRITICAL 🟡HIGH 🟢MEDIUM

**Section 2 (Option Analysis):**
- Feature comparison table between options
- Implementation gaps per option
- "Any tradeoff dimensions I'm missing?"

**Section 3 (Infrastructure GAPs):**
- Networking: VPC, subnets, routing, DNS
- Security: TLS, secrets, WAF, security groups
- IAM: roles, policies, permissions boundaries
- Monitoring: CloudWatch, alarms, dashboards, logging
- Auto-scaling: policies, thresholds, cooldown

**Section 4 (Implementation GAPs):**
- Terraform/IaC: existing modules, missing modules
- CI/CD: build, test, deploy pipeline gaps
- Config management: SSM, secrets, env vars

**Section 5 (Migration Path):**
- Break into 4-5 phases
- Each phase: 3-5 ordered steps with concrete deliverables
- "What happens first? What can be parallelized?"

**Section 6 (Risk Assessment):**
- High risk: could delay delivery or cause incidents
- Medium risk: concerning but manageable
- Each risk needs: description + specific mitigation

**Section 7 (Recommendations):**
- State selected approach with ✅ DECISION MADE
- 3-5 rationale points
- Implementation priority list (High/Medium/Low)

**Section 8 (Success Criteria):**
- Infrastructure criteria (deploy, scale, secure)
- Integration criteria (connect, auth, route)
- Performance criteria (latency, throughput, availability)

**Section 9 (Dependencies):**
- External dependencies (AWS services, third-party)
- Internal dependencies (other teams, platforms)
- Reference implementations with file paths

**Section 10 (Next Steps):**
- Immediate actions (this week)
- Short-term actions (this sprint)
- Long-term actions (future sprints)

### Progress Tracking

After each section, update a status comment at the top of the file:

```
<!-- PROGRESS: Executive Summary ✅ | S0 ⏳ | S1-S10 ❌ -->
```

This enables pause/resume — next session can read the file and continue.

## Format Rules (Auto-Enforce)

These are mechanical checks — enforce without asking:

| Rule | Check |
|------|-------|
| Severity markers | Only `🔴 CRITICAL`, `🟡 HIGH`, `🟢 MEDIUM` |
| Status markers | `✅` done, `❌` missing, `🔄` in progress, `⏳` blocked |
| Document lifecycle | `Draft → Under Review → Approved → Implementation → Complete` |
| File naming | `GAP_[PROJECT_NAME].md` (underscores, uppercase) |
| INSTRUCTION comments | Remove after section is filled |
| Placeholders | `[PLACEHOLDER]` — never leave half-filled |

## Cross-Template Consistency

The GAP document feeds into Template 02 (Requirements). Track these for the next skill:

- Each `❌` gap will become a `FR-X.Y.Z` requirement ID
- Gap severity maps to requirement priority
- Selected option constrains architecture in FIP (Template 03)

At completion, output a summary block that spec-require can consume:

```
## GAP → Requirements Handoff

| Gap ID | Description | Severity | → FR- ID (TBD by spec-require) |
|--------|-------------|----------|-------------------------------|
| GAP-01 | [description] | 🔴 CRITICAL | FR-?.?.? |
| GAP-02 | [description] | 🟡 HIGH | FR-?.?.? |
...
```

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Filling entire template in one pass | Section by section, confirm each |
| Inventing component names | Ask: "What do you call this component?" |
| Skipping the diagram section | ASCII diagrams reveal misunderstandings early |
| Using wrong severity | Challenge: "Is this really CRITICAL or can it wait?" |
| Forgetting file paths in baseline | Concrete paths make gaps actionable |
| Mixing option A and B analysis | Keep comparisons in separate subsections |
| Leaving INSTRUCTION comments | Remove after section confirmed |
| Not tracking progress | Update PROGRESS comment after each section |

## Completion

When all sections are filled and confirmed:

1. Remove all `<!-- INSTRUCTION: ... -->` comments
2. Remove PROGRESS tracking comment
3. Set document status to "Analysis Phase" (ready for review)
4. Output the GAP→Requirements handoff summary
5. "GAP analysis complete. Next: run `/spec-require` to convert these gaps into measurable requirements."
