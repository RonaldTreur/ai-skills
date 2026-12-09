# Developing Web Projects Provenance

This document records the implementation-lifecycle changes to
`developing-web-projects/SKILL.md`.

## Rebuild Recipe

Keep these behaviors:

1. Own web implementation defaults and architectural constraints.
2. Do not own issue sequencing, implementation state, or PR/review mechanics.
3. For standalone web work, provide a short outline and wait for approval.
4. Inside an approved issue implementation run, treat that outline as a
   checkpoint unless the work would deviate from web defaults or expand scope.

## Source Influence

### Existing Local Skills

- `implement-issue/SKILL.md`
- `project-manager/SKILL.md`
- `testing-orchestrator/SKILL.md`

What we took:
- Active implementation workflows need standing implementation authority once the issue is
  ready, while `developing-web-projects` still governs web choices.

Local adaptation:
- Added a scope boundary and clarified when the implementation outline is
  blocking versus informational.

### CSS Hygiene Discipline

- Date: 2026-05-29
- Sources: Nutlope Hallmark, GStack, Compound Engineering, Matt Pocock Skills

What we took:
- keep token usage deliberate instead of freelancing colors or spacing
- require CSS to stay explainable from real rendered markup and states
- prune removed structure in the same change that updates markup

Local adaptation:
- Added compact runtime rules for semantic selectors, no speculative selectors,
  same-patch pruning, duplicate/override cleanup, and token discipline without
  importing source-specific workflow text into the runtime skill.

## Formal Trail

- `methodology/disciplines/implementation-lifecycle.md`
- `methodology/ADAPTATION_LOG.md`

## Local Integration Decision (2026-11-05, skill-review pass)

Trimmed per `methodology/disciplines/skill-review-pass-2026-11.md`: rules
stated once, environment facts the agent can look up removed, branch-only
material moved behind gated references, harness-specific names removed. The
findings and the fixes applied are listed there per skill.

## Local Integration Decision (2026-11-08)

TypeScript preferences now point at type system discipline and boundary discipline in `references/principles.md` under `code-review`, from pstack (MIT). See `methodology/disciplines/pstack-review-2026-11.md`.
