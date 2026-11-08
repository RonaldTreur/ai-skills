# XState Skill Provenance

Local skill written from the user's own XState v5 conventions; no external
source for the structure, naming and design rules.

## pstack (2026-11-08)

- Source: <https://github.com/cursor/plugins/tree/main/pstack>
- Author: Lauren Tan
- Reviewed ref: `2776ddd2355d6d6c8747d3964600f28daf62f049` (v0.15.36)
- Reviewed files: `skills/statechart/SKILL.md`,
  `skills/create-formal-verification-skill/SKILL.md`
- License: MIT

What we took: the deliverable. Rules the reader agreed to, checked against
every reachable state, drawn as a statechart in the reader's words with each
breaking state marked and the shortest path to it; "never weaken a rule to make
it hold"; replay a bug path against the real code before trusting the model.

How it was adapted: XState-native instead of TLA+ and TLC. The machine is the
model, `@xstate/graph` (3.x) walks it, rules are predicates over the snapshot,
and the check lives in the project's test runner. Decided 2026-11-08 after a
prototype on an internal dashboard's four-state machine found three real rule
breaks in under a second (see `references/rule-check.md`). TLA+ stays the
answer only for protocol-level questions outside a machine.

Rejected: pstack's bundled TypeScript runner, the TLA+ toolchain install, and
the view-module file format; the chart is generated from the adjacency map
directly.

See `methodology/ADAPTATION_LOG.md` (entry dated 2026-11-08) and
`methodology/disciplines/pstack-review-2026-11.md`.
