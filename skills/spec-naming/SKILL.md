---
name: spec-naming
description: Use when the user mentions "naming rules", "命名规范", "naming convention", "resource naming", "tagging standards", or needs consistent naming patterns across AWS/Terraform/infrastructure resources
---

# Spec Coding: Naming Rules

## Overview

**Announce at start:** "I'm using the spec-naming skill to define naming conventions."

**REQUIRED BACKGROUND:** You MUST understand spec-architect — the FIP document defines the resource types and environment structure that naming rules must cover.

Guide the user through filling the 05_Naming_Rules_Template. Define consistent naming conventions for all infrastructure resources (AWS, Terraform, databases) with environment suffixes, tagging standards, and automated validation. Read the bundled template: `./template.md`.

**Output location**: Save to `specs/_shared/NAMING_[PLATFORM].md`. This is a platform-level document — one naming standard shared across all projects. If `specs/_shared/NAMING_*.md` already exists, ask: "Update existing naming rules or create new?"

This is a cross-cutting template — referenced by Templates 01-04 for resource naming and by Template 08 for naming dependencies.

## Checklist

You MUST create a TodoWrite task for each item and complete them in order:

1. [ ] Load FIP context to identify all resource types
2. [ ] Define General Principles (separator, case, max length)
3. [ ] Per-resource naming patterns (Lambda, ALB, ECS, S3, IAM, SG, CloudWatch, SSM, Terraform)
4. [ ] Environment suffix rules (dev/test/staging/prod)
5. [ ] Tagging standards (7 required tags)
6. [ ] Validation script (bash, runnable, checks all resource types)
7. [ ] Migration guide (if renaming existing resources)
8. [ ] Self-Review (see below)

<HARD-GATE>
Every resource name pattern must include environment suffix. No hardcoded resource names in validation script.
</HARD-GATE>

## Self-Review (MANDATORY before handoff)

1. **AWS limits:** Any name pattern exceed service max length? (ALB=32, S3=63)
2. **Validation script:** Runnable with `bash validation.sh`? Returns non-zero on violations?
3. **Tag completeness:** All 7 required tags defined for every resource type?

Fix issues inline.

```bash
grep -c '\-dev\|\-test\|\-staging\|\-prod' specs/_shared/NAMING_*.md
bash validation.sh 2>&1
```

## When to Use

- After or alongside FIP (spec-architect) when resource types are known
- User says "naming", "命名", "convention", "tagging"
- New project needs naming standards before any resources are created
- Existing project lacks consistent naming and needs governance

Skip if the organization already has enforced naming standards (just reference them).

## Core Pattern

### Pre-Flight

First, check if platform naming rules already exist:
```bash
ls specs/_shared/NAMING_*.md 2>/dev/null
```
If found: "Existing naming rules found. Update this or create new?"

Then check FIP/REQ for resource types. "I see [N] resource types. I'll define naming rules for each."

### State Machine

```
LOAD FIP/REQ → HEADER → PRINCIPLES
  → RESOURCE NAMING (per type: Lambda, API Gateway, DynamoDB, S3, IAM, SG, CloudWatch, SSM, Terraform, etc.)
  → ENVIRONMENT SUFFIXES → TAGGING STANDARDS
  → VALIDATION SCRIPT → MIGRATION GUIDE
```

### Key Sections

**General Principles**: "What's your naming philosophy? Max length? Separator character? Case convention?" Typical: `{project}-{environment}-{resource-type}-{name}`.

**Resource Naming** (per type): For each resource type, define pattern, example, and validation regex. "For ALBs: pattern = `{project}-{env}-alb`. Example: `card-service-dev-alb`."

**Environment Suffixes**: Standard suffixes for dev/test/staging/prod. Pull from FIP multi-env config.

**Tagging Standards**: 7 required tags (Environment, Project, CostCenter, ManagedBy, Owner, Compliance, AutoStop). "Which tags are mandatory per your org policy?"

**Validation Script**: Bash script skeleton that validates naming compliance. "I'll draft a validation script. What checks matter most?"

## Format Rules

| Rule | Check |
|------|-------|
| Naming pattern | `{project}-{env}-{type}-{name}` with lowercase + hyphens |
| Environment suffixes | `-dev`, `-test`, `-staging`, `-prod` |
| No hardcoded values | Patterns use `{placeholders}`, examples show real values |
| Validation script | Runnable bash, checks all resource types |

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Names too long for AWS limits | Check service-specific max lengths (ALB=32, S3=63, etc.) |
| Forgetting environment suffix | Every resource name includes `-{env}` |
| Mixed case conventions | Pick one (lowercase-hyphens or PascalCase) and enforce |
| Tags defined but not enforced | Validation script must check tags |

## Completion

1. Remove INSTRUCTION comments
2. Set status to "Under Review"
3. "Naming rules complete. These will be referenced by all other templates. Run the validation script in CI/CD to enforce."
