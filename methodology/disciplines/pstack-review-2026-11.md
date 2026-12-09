# Discipline Review: pstack (November 2026)

- Date: 2026-11-05
- Reviewer: Claude (Fable 5.1), with Ronald
- Branch: `docs/pstack-review-2026-11` (stacked on `docs/pocock-rereview-2026-11`)
- Local files reviewed: the 27 skills as they stand after the November 2026
  slices, with `code-review`, `debugging`, `testing`, `implement-issue`,
  `building-xstate-state-machines`, `documentation-handoff`, `retro` and
  `project-manager/references/delegation.md` read in full for the overlap map
- External sources reviewed: pstack at
  `2776ddd2355d6d6c8747d3964600f28daf62f049` (v0.15.36); see
  `../sources/pstack.md` for scope
- Status: research complete; first slice (principles, red flags, proof ladder) landed 2026-11-08

Same method as `matt-pocock-rereview-2026-11.md`. Ranked on fit with work projects
(regulated customer-data flows, shared SDKs and apps consumed by many
integrators, Web Components, XState v5, TypeScript) and personal projects (GitHub, Cloudflare, vanilla
web), whether a local owner exists, adaptation cost, and whether it pushes the
library toward smaller rather than larger.

## 1. What pstack is

Not a skill library in Pocock's sense. It is one agent style (`poteto-mode`,
3,397 words) with 23 playbooks, 24 one-principle leaf skills it indexes
inline, and 33 workflow skills it routes to. Everything except `setup-pstack`
is user-invoked, so its always-loaded cost is one description. Its bet is the
opposite of the November decisions here: a single big router that choreographs
every task, multi-model subagent panels for design, review and research, and
Cursor-specific mechanics throughout. Its principles, however, are exactly the
kind of instruction the local five-kind classification says survives model
improvement: preferences and gates, each short, each with its trigger in the
description.

## 2. Ordered relevance for Ronald's work

### Tier 1: adopt as ideas now, into existing owners

| # | pstack | Why it matters here | Local owner today | Recommendation |
| --- | --- | --- | --- | --- |
| 1 | The 24 principles, as a layer and a format | The library has procedures and gates but no stated engineering principles. pstack shows the cheap shape: one rule per file, "Apply when" in the description, the rule in the body, an index in the hub, zero context cost until read. The rules themselves fit work code: model-the-domain (a state machine over scattered booleans), type-system-discipline (brand a national identifier, parse at the boundary), boundary-discipline, make-operations-idempotent (flows that resume after a crash or a retried webhook), prove-it-works, fix-root-causes, attack-the-premise, minimize-reader-load, separate-before-serializing-shared-state. | None | One reference file, not 24 skills: about twelve principles at under 100 words each, reachable from `code-review`, `debugging`, `implement-issue` and `developing-web-projects` by pointer, and steerable by name in prompts ("use subtract before you add"). A user-invoked leaf set would be unreachable from model-invoked skills (SKILL-MECHANICS rule), so a reference wins. |
| 2 | `statechart` and `create-formal-verification-skill` | Work-project user flows are state machines with rules that must never break: no data leaves before the user has agreed, no irreversible step before authentication, every error state has an exit. pstack checks a model against such rules and draws the result in the reader's words, with the shortest path to each break. That deliverable is what a product owner or security reviewer can judge. | `building-xstate-state-machines` (rules for writing machines, no rule check) | Adopt the deliverable, not the toolchain. XState already is the model; `@xstate/graph` path generation can give "shortest path to a state that breaks rule X" without TLA+. Add a "Check the machine" section to the XState skill: state each rule the reader agreed to, generate paths, mark breaking states, draw the Mermaid statechart in the reader's words. The TLA+ route stays an option for protocols that are not XState machines. |
| 3 | `blast-radius` | Shared SDKs and components are consumed by many integrators and apps; a small change breaks something three hops away. pstack's rule: find the one fact the change is safe because of, prove it by running code, and grade the proof on a five-rung ladder (said so, pointed at the line, walked the bad case, ran it, reproduced it). | `code-review` (file:line evidence) and the PR body in `implement-issue` | Add the ladder as the evidence bar for P0 and P1 findings in `code-review`, and a "Blast radius" line to the PR body (Pocock's `pr` says the same, so both sources converge). |
| 4 | `correct` | Ronald's `retro` proposes environment changes; `correct` says where a fix goes: architecture first, then types, then a lint whose error names the fix, then a test, docs last, and keeps a table pairing each rule with what enforces it. | `retro` (review-rules category), `skill-review` | Fold the four-level ladder and the rule table into `retro`'s proposal format. No new skill. |
| 5 | `technical-writing` and `unslop` | Ronald writes RFCs, wiki pages, bilingual release notes, release announcements and PR bodies. Nothing local states a writing standard. Diátaxis mode-pick, STE rules (one instruction per sentence, keep articles, one word per action) and the catalogue of AI tells (em dashes, colon connectors, "not just X but Y", inline-header lists) are all usable as is. The em-dash ban is already in the global instructions. | `documentation-handoff` (artifact roles, no style), the work-specific `create-*` skills outside this repo | A compact writing reference (about 300 words) under `documentation-handoff`, pointed at by its handoff and ADR steps and by the work-specific prose skills when that pass happens. |
| 6 | `opening-a-pr` body shape | "The PR body is a one-minute briefing for a reviewer who has the diff": Why, What changed, Scope, Tradeoffs, Blast Radius, Verification. Conventional Commits title. Matches the global commit convention and Pocock's `pr`. | `implement-issue` PR body list (linked issue, scope, acceptance criteria, docs, ADRs, checks, review findings, follow-ups) | Merge the two lists into the six headings; keep "linked issue" under Why and "review findings" under Verification. Closed 2026-12-08 by the `write-pr-description` skill, which `implement-issue` and `documentation-handoff` now point at; the author's side of blast radius (the one fact the change is safe because of, how far it was proven, where the author looked beyond the diff) was added to its merge-risk step the same day, and the whole method then moved into its own `blast-radius` skill, which `code-review` and `write-pr-description` both apply. |

### Tier 2: adopt one idea each

| # | pstack | Idea worth taking | Local owner | Recommendation |
| --- | --- | --- | --- | --- |
| 7 | `principle-test-behavior-not-implementation` | The two imagined edits: break the behavior and the test must fail; change the internals and the test must pass. Sharper than the four authoring questions as a tie-breaker. | `testing` authoring gate | Add as the fifth line of the gate. |
| 8 | `architect/references/design-red-flags.md` | Eight red flags written for a repo edited by agents that copy the nearest example: shallow module, information leakage, temporal decomposition, pass-through method, split ownership, two ways to do one task, importable internals, hand-synced list. Fills the architecture gap the Pocock review left open. | `code-review/references/architecture.md` | Replace the SOLID checklist's weaker items with these eight; skip `architect`'s arena machinery. "Usage first, types derived from it" goes into `implement-issue`'s loop as one line. |
| 9 | `interrogate` | A finding survives only when a run proves it; "no verified findings" is a valid result. | `code-review` Evidence Rules | One sentence: a P0 carries the command and output that shows it. The multi-model panel stays out. |
| 10 | Refactoring playbook | Pin the behavior contract before moving structure; the success measure is reduced reader load, revert otherwise; migrate callers and delete the old API in one wave. | None (local has no refactor gate) | Three lines in `implement-issue` under a Refactor heading. |
| 11 | `tdd` | Prefer no new test over a bad test; when a failing test is impractical, use the closest executable check; report failing-before evidence or say why it could not be shown. | `debugging`, `testing` | Add the report rule to `debugging`'s handoff. |
| 12 | `principle-attack-the-premise` | After two fixes sharing one premise fail the same gate, write the premise down and test it before a third. | `debugging` (three-attempts rule) | One line next to the three-attempts rule. |
| 13 | `why` | Evidence categories (tracker, long-form docs, chat, observability, errors, analytics) with null results recorded, and the output shape What we found, What we can infer, Competing hypotheses, What we don't know, Sources consulted. The tracker, the doc space and the chat are reachable by MCP at work. | `create-wiki`, `read-wiki` (outside this repo), `documentation-handoff` ADRs | Idea for the work-skills pass: ADR archaeology and wiki ingestion could use the output shape. Not for this repo now. |
| 14 | `create-verification-skill` feature map | One file per user-facing feature: how to reach it, how to drive it, what observable end state proves it, gotchas; plus a "doctor" check before driving. | `testing` templates, `browser-qa` | Consider a feature-map template next to `TEST_PLAN.md` for the user-flow apps. Deferred until a project needs it. |
| 15 | Delegation rules in `poteto-mode` | Fresh subagent with consolidated scope rather than resuming; you own every subagent's work and write your own summary. | `project-manager/references/delegation.md` | One line each. |

### Tier 3: skip

- `poteto-mode` itself, the 23 playbooks, `figure-it-out`, `orchestrate`,
  `autopilot-*`, `babysit`, `shipping`: process choreography and PR driving
  that the desktop app and the November trim already cover or deliberately
  removed.
- `arena`, `swarm`, `how`, `reflect`, `show-me-your-work`, `ketchup`,
  `recall`, `teach`: multi-model fan-out or catch-up mechanics bound to
  Cursor's subagent and model fields. `reflect` is `retro`; `ketchup` is the
  app's own wrap-up.
- `no-comments` and `comment-sicko`: a persona with a harness-specific agent
  type. The rule it enforces (a comment only for a non-obvious why) is one
  line already in `code-review`.
- `setup-pstack`, `automate-me`, `poteto-help`, `make-bot-ui`,
  `ketchup-video`, `bro`, `in-your-own-words`, `sharpen`, the maintain-*
  skills, the benny automation: Cursor plumbing or taste.
- `typescript-best-practices`: good table, but `developing-web-projects` and
  the type-system principle cover it, and its `paths` key is Cursor-only.
- `benchmark-checklist` and `explain-the-number`: sound, rarely needed here.

## 3. Overlap map against the local library

| Discipline | pstack | Local | Verdict |
| --- | --- | --- | --- |
| Principles | 24 leaf skills, indexed in the hub | none | Gap. One reference file. |
| Debugging | bug-fix playbook, fix-root-causes, attack-the-premise, tdd | `debugging` 517 words | Local already has repro, seam, rerun and the three-attempts gate. Take attack-the-premise and the failing-before report rule. |
| Code review | interrogate, blast-radius, design-red-flags, minimize-reader-load | `code-review` 760 words plus references | Take the proof ladder, the run-proven bar for P0, the eight red flags. |
| Testing | test-behavior-not-implementation, sequence-verifiable-units, feature map | `testing` 700 words | Take the two-edit test. The authoring gate already covers the rest. |
| Implementation | feature and refactoring playbooks, opening-a-pr | `implement-issue` 850 words | Take the PR body shape, usage-first, and three refactor gates. |
| Architecture | architect, design-red-flags, model-the-domain, type-system-discipline, boundary-discipline | gap noted in the Pocock review | Fill with the red flags and the principles reference, not a skill. |
| State machines | statechart, formal verification | `building-xstate-state-machines` | Take the rule-check deliverable, XState-native. |
| Writing | technical-writing, unslop | `documentation-handoff`, work-specific prose skills | Take a compact writing reference. |
| Retro and skill meta | reflect, correct, encode-lessons, authoring-a-skill | `retro`, `skill-review` | Take correct's ladder and rule table into `retro`. |
| Delegation | guard-the-context-window, separate-before-serializing, fresh subagents | `delegation.md` | Two lines. |
| Lifecycle and PR driving | orchestrate, autopilot, babysit, shipping | `project-manager`, `gh-pipeline`, the app's PR monitor | Skip. |

Net effect if everything above lands: zero new skills, three new reference
files (principles, writing, and the red flags replacing part of an existing
one), and about 25 added lines across five skills. The library stays at 27.

## 4. What this source says about the "fewer skills" direction

pstack is the counter-example that confirms the rule. It has 58 skills, but 57
cost nothing per turn, and the one always-loaded description is a setup
command. Its principles are the shortest files in the set (54 to 451 words)
and the ones its author steers with by name. Its longest files are the router
and the playbooks, which are choreography, and which the author pins to
Cursor's mechanics because choreography needs a harness. The local trim cut
the same kind of text for the same reason. The lesson to keep is the shape of
the principles, not the shape of the mode.

## 5. Open questions for Ronald

1. **Decided 2026-11-08:** one reference file, `principles.md` at the
   repository root, outside the skill system so every skill can reach it.
   Twelve rules to start, under 100 words each, trigger first: laziness
   protocol, subtract before you add, minimize reader load, attack the
   premise (core); model the domain, type system discipline, boundary
   discipline, make operations idempotent (architecture); prove it works, fix
   root causes, sequence verifiable units, test behavior not implementation
   (verification). Experience first, exhaust the design space, never block on
   the human and guard the context window stay where they already are
   (`frontend-design`, the harness, `delegation.md`). If the file outgrows
   twelve, split by group, never into skills.
   Landed 2026-11-08 as `code-review/references/principles.md` rather than at
   the repository root: the installed library is a set of per-skill symlinks,
   so a root file would not travel, and the repo convention names references
   as "`references/x.md` under [[skill]]". The red flags, the proof ladder
   and the P0 bar landed in the same slice (log entries dated 2026-11-08).
2. **Decided 2026-11-08:** XState-native. A rule is a predicate over state
   and context; `@xstate/graph` explores the reachable states from sample
   events and returns the shortest path to each state where a predicate
   fails; the chart is drawn from the same graph with labels in the reader's
   words. The check lives in the project's own test runner. TLA+ stays the
   answer only for protocol-level questions outside the machine, with the
   same deliverable shape. Next step: a prototype against one real work-project
   flow machine with two or three rules the product side would recognise,
   in that project's repository, before `building-xstate-state-machines`
   changes. Prototyped the same day on an internal dashboard's four-state
   machine (170 lines, 15 event types): five rules ran in under a second and
   three broke, none of them reached by the existing unit tests. Landed as a
   "Check The Machine" section and `references/rule-check.md` (log entry
   2026-11-08). Lessons: `@xstate/graph` 2.x crashes against XState 5.3x, 3.x
   works; invoked actors are stubbed and their done and error events fed as
   samples; `serializeState` must project context to what the reader can see
   or the walk explodes; the first path to a state is the shortest.
3. Does the writing standard apply to the work-specific prose skills (release
   notes, announcements, wiki pages, both languages) as well as to this repository's
   docs? If yes, it belongs in the work-skills pass.
4. Is `why`'s evidence sweep across the tracker, the doc space and chat worth adding to
   `create-wiki` or to ADR archaeology in `documentation-handoff`?
5. Confirm that the router and playbooks are skipped entirely, including the
   well-made ones (`refactoring`, `opening-a-pr`), with only their gates taken.

## 6. Recommended next discipline

Code review and architecture first: the principles reference, the eight red
flags, the proof ladder and the run-proven bar land in one slice on
`code-review`, `debugging` and `implement-issue`. The XState rule check is the
second slice and the one with the highest value at work; it needs a prototype
against a real journey machine before the skill text changes.

## 7. First slice: verification (2026-11-08)

- Audit over both roots: clean; `code-review` not flagged.
- A separate agent reviewed the twelve principles, the red flags and the
  changed hunks. All twelve principles are under 100 words with recognisable
  triggers; it judged prove-it-works and sequence-verifiable-units near no-ops
  against the local gates, which is accepted: they exist as names to steer
  with. Findings applied: the P0 and P1 bar now distinguishes a runtime claim
  (carries the run) from an absence finding (anchors to the spec line), which
  it had contradicted; "as far down the ladder" became "as far toward a
  reproduction"; step 4 names the three principles a review bends instead of
  the whole file; the severity table no longer says "SOLID violation"; the
  Liskov contract check survives as a contract-narrowing red flag; the
  review-output template gained an Evidence line per finding; the
  boundary-parse sentence lives once; the back-link list left the principles
  file. Verdicts after fixes: PASS for every file.

## 8. Later slices

- 2026-12-08: `write-pr-description` closed the PR briefing item; `blast-radius` became its own skill.
- 2026-12-09: `correct`'s enforcement ladder folded into `retro`; the writing standard landed as `documentation-handoff/references/writing.md`. All six Tier 1 items are now applied.
