# Source Inventory: pstack (cursor/plugins)

- Source URL: https://github.com/cursor/plugins/tree/main/pstack
- Author: Lauren Tan (poteto), React core team, Cursor
- License: MIT
- Commit reviewed: `2776ddd2355d6d6c8747d3964600f28daf62f049` (2026-11-05), plugin
  version 0.15.36
- Retrieved: 2026-11-05 via shallow sparse clone of `cursor/plugins` limited to
  `pstack/`
- Reviewer: Claude (Fable 5.1), with Ronald
- Local clone/path, if any: session scratchpad only; not kept

## Scope Reviewed

- `README.md`, `plugin.json`, `LICENSE`
- `docs/harness/claude-code.md` (the Cursor-to-Claude-Code name mapping)
- `docs/guide/08-principles.md`
- `skills/poteto-mode/SKILL.md` in full, plus playbooks `opening-a-pr`,
  `bug-fix`, `feature`, `refactoring` (head)
- All 24 `skills/principle-*/SKILL.md`
- `skills/architect/` (SKILL and `references/design-red-flags.md`),
  `blast-radius`, `interrogate`, `correct`, `reflect`, `how`, `why`,
  `statechart`, `create-verification-skill`,
  `create-formal-verification-skill`, `typescript-best-practices` (SKILL and
  pattern headings), `technical-writing`, `unslop`, `show-me-your-work`,
  `tdd`, `figure-it-out`, `ketchup` (head), `no-comments`,
  `agents/comment-sicko.md` (head)
- Frontmatter and description of every other skill (58 in all)

Not read: the `benny` automation pack (Cursor Automations only), the remaining
19 playbooks, `why/references/*`, `reflect/references/*`, `poteto-help`,
`setup-pstack`, `automate-me`, `make-bot-ui`, `ketchup-video`, `recall`,
`teach`, `arena`, `swarm`, the maintain-* skills.

Findings and the ranked relevance list live in
`../disciplines/pstack-review-2026-11.md`.

## Shape of the Source

- 58 skills: 24 one-principle skills (54 to 451 words each) and 34 workflow
  skills. 57 are user-invoked (`disable-model-invocation: true`); only
  `setup-pstack` is model-invoked. Always-loaded cost is therefore near zero.
- One router skill, `poteto-mode` (3,397 words), carries an inline index of
  the 24 principles, a non-negotiables list, autonomy rules, subagent and
  model-routing rules, and a table of 23 playbooks. It is meant to be typed at
  the start of every non-trivial task.
- About 96,000 words in total, including the guide and the automation pack.
- Cursor-first: `Task` with `subagent_type`, model slugs
  (`grok-4.7-xhigh-fast`, `claude-opus-5-5-xhigh`), a `pstack-models.mdc`
  rule, `/loop`, Bugbot, Cursor Automations, cloud agents. A Claude Code
  adapter maps names; several steps are "skipped in Claude Code".
- Frontmatter keys beyond the standard: `paths` (Cursor glob auto-attach),
  `icon`, `color`.

## Relevant Disciplines

- Principles as a layer (none locally)
- Architecture and design before code
- Code review, blast radius, adversarial findings
- Debugging and regression tests
- State machines and formal checks (XState locally)
- Technical writing and prose hygiene
- PR authoring
- Retrospectives and enforcing lessons

## Strong Ideas

- **One principle per file, trigger in the description, rule in the body,
  index in the hub.** Principles are preferences and gates, the two kinds of
  instruction that survive model improvement, and they cost nothing until
  read.
- **Blast radius proof ladder**: said so, pointed at the line, walked the bad
  case, ran it, reproduced it in the app. Find the one fact a change is safe
  because of, and prove that fact by running code.
- **Findings survive only when a run proves them** (`interrogate`); "no
  findings" is a valid result.
- **Two imagined edits** decide whether a test is behavior or implementation:
  break the behavior (test must fail), change the internals (test must pass).
- **Fix each repeated mistake at the highest level that works**: architecture,
  then types, then a lint whose error names the fix, then a test, docs last;
  keep a table pairing each rule with what enforces it (`correct`).
- **Statechart deliverable**: a model of a flow, checked against rules the
  reader agreed to, drawn in the reader's words with the shortest path to each
  rule break.
- **Design red flags**: shallow module, information leakage, temporal
  decomposition, pass-through method, split ownership, two ways to do one
  task, importable internals, hand-synced list.
- **Usage first**: write the caller's usage, derive the type sketch from it.
- **PR body as a one-minute briefing**: Why, What changed, Scope, Tradeoffs,
  Blast Radius, Verification; Conventional Commits title.
- **Refactoring gates**: pin the behavior contract before moving structure;
  the success measure is reduced reader load; revert otherwise.
- **Attack the premise**: after two fixes sharing one premise fail the same
  gate, write the premise down and test it before a third fix.
- **Prefer no new test over a bad test**, and report failing-before evidence
  or say why it could not be shown (`tdd`).
- **Writing**: pick the Diátaxis mode first; STE rules (one instruction per
  sentence, keep articles, one word per action); an explicit catalogue of AI
  tells to cut.
- **Evidence categories for "why"**: source control, tracker, long-form docs,
  chat, observability, error tracking, analytics; null results are recorded,
  not skipped.

## Adoption Risks

- The router and playbooks are process choreography of the kind the local
  library removed in November 2026; adopting them would reverse that
  direction.
- Multi-model fan-out (`arena`, `swarm`, `interrogate`, `how`, `why`,
  `reflect`) depends on Cursor's model slugs and subagent fields. Harness-bound
  by the 2026-11-03 decision; the ideas transfer, the mechanics do not.
- `typescript-best-practices` uses the Cursor-only `paths` key to auto-attach.
- `statechart` and `create-formal-verification-skill` need a TLA+ toolchain
  (TLC, Java via mise) and a bundled TypeScript script.
- `comment-sicko` is a persona with its own voice; taste conflict and a
  harness-specific `subagent_type`.
- Several skills are long (1,000 to 3,400 words). Adopt gates and vocabulary,
  not the text.
- The author states "i don't believe in planning"; `start-new-project` and
  `project-manager` encode the opposite stance deliberately.

## Re-Review Trigger

The plugin ships point releases weekly. Re-review when the principles set or
`blast-radius`, `statechart`, `correct`, `technical-writing` or `unslop` change
materially, or in six months.
