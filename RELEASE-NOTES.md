# Release Notes

## v1.0.0 (2026-05-20)

Initial release.

### Skills
- **spec-gap** — GAP analysis: baseline assessment, architecture comparison, gap identification
- **spec-require** — Requirements: FR-X.Y.Z format, measurable acceptance criteria, multi-environment configs
- **spec-architect** — FIP: Mermaid diagrams, component design, risk assessment, phased implementation plan
- **spec-tasklist** — Task list: granular work items with estimates, evidence, dependencies, Status Update Protocol
- **spec-naming** — Naming rules: resource naming patterns, environment suffixes, tagging standards
- **spec-failure** — Failure patterns: deployment failure catalog, pre-deployment checklists
- **spec-autoconf** — Auto task config: YAML configuration for Sub-Agent automated execution (v2)
- **spec-infra** — Infra dependency rules: environment promotion, deployment blockers, validation checklists

### Design Principles
- TodoWrite checklist enforcement on every skill
- Self-review loop with verification commands before handoff
- `<HARD-GATE>` blocks for non-negotiable rules
- REQUIRED BACKGROUND cross-skill dependencies
- Anti-pattern detection with named rationalization counters
- Bundled `./template.md` in each skill directory
- TDD-verified baseline testing on spec-gap

### Installation
```bash
claude plugins install github.com/lew/spec-coding
```
