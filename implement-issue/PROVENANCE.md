# Implement Issue Provenance

This document records the source material that shaped
`implement-issue/SKILL.md`.

## Rebuild Recipe

Keep these behaviors:

1. Treat this skill as the canonical active-issue implementation workflow.
2. Execute one ready GitHub issue or backlog slice at a time.
3. Use the repo's active integration branch, preferring `dev` only when the repo
   actually has one.
4. Use vertical behavior-first TDD: behavior, failing test, minimal code,
   verification, refactor while green, repeat.
5. Prefer Vectrix for substantial implementation, with a coordinating agent
   reviewing, fixing, and verifying when appropriate.
6. Run P0-P3 review and, for non-trivial PRs, one independent review pass.
7. Use `browser-qa` for user-visible browser checks and post-merge QA.
8. Build features so browser QA can actually reach them, including safe
   non-production auth paths for protected flows.
9. Maintain `DELIVERY_STATE.md` and GitHub issue/PR state for recovery.
10. Keep project lifecycle concerns in `project-manager`.
11. Avoid rereading broad planning docs already summarized by `project-manager`
   unless the selected issue needs them.

## Source Influence

### SuperPowers

- Source: <https://github.com/obra/superpowers>
- Reviewed ref: `f2cbfbefebbfef77321e4c9abc9e949826bea9d7`
- Reviewed material: `skills/subagent-driven-development/SKILL.md`,
  `skills/subagent-driven-development/implementer-prompt.md`,
  `skills/executing-plans/SKILL.md`, `skills/writing-plans/SKILL.md`
- License: MIT

What we took:
- Fresh implementation agents or subagents when delegation helps.
- Status vocabulary: done, done-with-concerns, needs-context, blocked.
- Review order: spec compliance before quality review.
- Escalate instead of forcing through uncertainty.

Local adaptation:
- Kept delegation optional and Vectrix-first, while reserving "subagent" for
  actual spawned Codex/OpenClaw subagents.
- Replaced SuperPowers-specific TodoWrite/worktree mechanics with local branch,
  `DELIVERY_STATE.md`, GitHub issue/PR, code review, and independent review
  gates.

### Matt Pocock Skills

- Source: <https://github.com/mattpocock/skills>
- Reviewed ref: `b8be62ffacb0118fa3eaa29a0923c87c8c11985c`
- Reviewed material: `skills/engineering/tdd/SKILL.md`
- License: MIT

What we took:
- Behavior-first testing through public interfaces.
- Avoid horizontal "write all tests first, then all implementation" sequencing.
- Use vertical tracer bullets: one failing test, minimal implementation, repeat.

Local adaptation:
- Applied this inside the issue implementation workflow while still preserving a
  higher-level `TEST_PLAN.md` and issue acceptance criteria.

### Compound Engineering

- Source: <https://github.com/everyinc/compound-engineering-plugin>
- Reviewed ref: `5297a9440fa009822ceef8052b9e644e782281e1`
- Reviewed material: `docs/skills/ce-plan.md`
- License: MIT

What we took:
- Plans should capture guardrails, decisions, scope, units, risks, and test
  scenarios, not brittle implementation choreography.
- Implementers should decide exact code with the current codebase in front of
  them.

Local adaptation:
- The workflow reads plans and tests as guardrails but does not require
  pre-written code snippets or micromanaged implementation steps.
- Runtime intake reads only issue-relevant project docs when a compact
  `project-manager` handoff already exists.

### GStack

- Source: <https://github.com/garrytan/gstack>
- Reviewed ref: `61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c`
- Reviewed material: `autoplan/SKILL.md`, plan-review skill set
- License: MIT

What we took:
- Plan/review pipelines should surface close calls and decisions instead of
  silently guessing.

What we rejected:
- GStack setup hooks, telemetry, session stores, generated preambles, and
  auto-update machinery.
- GStack browser-QA details now live in `browser-qa/SKILL.md`; this skill only
  calls that specialist workflow.
- Features that introduce protected browser flows without a safe QA auth path.
  Implementation must provide or document test access before merge.

### Existing Local Skills

- `project-manager/SKILL.md`
- `developing-web-projects/SKILL.md`
- `testing-orchestrator/SKILL.md`
- `test-planning/SKILL.md`
- `browser-qa/SKILL.md`
- `code-review/SKILL.md`
- `debugging/SKILL.md`

What we took:
- Existing `dev` branch policy, Vectrix-first default, Cloudflare/web defaults,
  P0-P3 code-review gate, and durable recovery discipline.

## Formal Trail

- `methodology/disciplines/implementation-lifecycle.md`
- `methodology/disciplines/browser-qa.md`
- `methodology/ADAPTATION_LOG.md`
- source inventories under `methodology/sources/`

## Local Integration Decision (2026-11-03)

Skills stay harness-agnostic and describe the work and its gates, never who
performs them (see `methodology/disciplines/role-script-removal-2026-11.md`).
In this skill, the Vectrix preference, the loop-evidence report fields, the Codex/OpenClaw subagent naming, the Claude-review default and the `autoreview` helper reference were removed; delegation and the review gate now verify the artifact (branch, commits, test output, PR) rather than a report.

## Local Integration Decision (2026-11-05, skill-review pass)

Trimmed per `methodology/disciplines/skill-review-pass-2026-11.md`: rules
stated once, environment facts the agent can look up removed, branch-only
material moved behind gated references, harness-specific names removed. The
findings and the fixes applied are listed there per skill.

## Local Integration Decision (2026-11-08)

The implementation loop's first step now names the data shape and its organizing structure (model the domain) and writes the caller's usage before the types, from pstack's feature playbook and architect skill (MIT); pointer to `references/principles.md` under `code-review`. See `methodology/disciplines/pstack-review-2026-11.md`.
