# Adaptation Log

This log records how external agent-methodology sources influence this repository.

Use one entry for each material adoption, adaptation, inspiration, rejection, deferral, or supersession.

## Entry Template

```yaml
id:
date:
discipline:
status:
source:
source_url:
source_ref:
source_path:
license:
local_target:
influence_type:
summary:
local_adaptation:
rationale:
credit_note:
reviewer:
next_review:
```

## Entries

```yaml
id: 2026-05-25-agent-delegation-owner-skill
date: 2026-05-25
discipline: agent-orchestration-and-delegation
status: adopted
source: SuperPowers; Compound Engineering; GStack; Matt Pocock Skills
source_url: https://github.com/obra/superpowers; https://github.com/everyinc/compound-engineering-plugin; https://github.com/garrytan/gstack; https://github.com/mattpocock/skills
source_ref: f2cbfbefebbfef77321e4c9abc9e949826bea9d7; 5297a9440fa009822ceef8052b9e644e782281e1; 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/dispatching-parallel-agents/SKILL.md; skills/subagent-driven-development/SKILL.md; plugins/compound-engineering/skills/ce-code-review/references/subagent-template.md; plugins/compound-engineering/skills/ce-compound/SKILL.md; review/SKILL.md; autoplan/SKILL.md; skills/engineering/grill-with-docs/SKILL.md
license: MIT
local_target: agent-delegation/SKILL.md; agent-delegation/PROVENANCE.md; implement-issue/SKILL.md; project-manager/SKILL.md; project-kickoff/SKILL.md; testing-orchestrator/SKILL.md; e2e-playwright/SKILL.md; frontend-design/SKILL.md; README.md; methodology/disciplines/agent-orchestration-delegation.md; methodology/DISCIPLINES.md
influence_type: structural
summary: Delegation mechanics should live in one shared owner skill, but delegation should remain selective rather than default.
local_adaptation: Created agent-delegation with tight trigger wording, delegation packets, write scopes, parallel-safety checks, explicit statuses, controller duties, and compact prompt shape; owner skills now point to it for mechanics while keeping ordinary one-agent work local.
rationale: The project lifecycle now has multiple owner skills. Shared delegation mechanics reduce drift, improve recoverability, and prevent subagent confusion without importing heavyweight external choreography or encouraging unnecessary multi-agent overhead.
credit_note: Adapted mainly from SuperPowers delegation patterns, with Compound controller/leaf-agent boundaries, GStack specialist-pass discipline, and Matt Pocock context-question calibration.
reviewer: Merlin
next_review: After the gh-pipeline automation slice decides how labels route work to agents
```

```yaml
id: 2026-05-25-frontend-design-input-taxonomy
date: 2026-05-25
discipline: frontend-design
status: adapted
source: former local ui-design-prompt skill
source_url: local file
source_ref: 2026-05-25 local review
source_path: /Users/merlin/Development/skills/ui-design-prompt/SKILL.md
license: repository-local material
local_target: frontend-design/SKILL.md; frontend-design/PROVENANCE.md
influence_type: behavioral
summary: Frontend design variants should account for task, context, examples, behavior, and constraints, and should cover the relevant user flow.
local_adaptation: Added lightweight design-input checks and full-flow/page-map expectations while rejecting fixed questionnaires, hard-coded model choice, and Vite-only generation assumptions.
rationale: The input taxonomy improves design completeness, but frontend-design should remain an approval workflow for divergent variants rather than a prompt-builder/code-generator wrapper.
credit_note: Adapted from the former local ui-design-prompt skill.
reviewer: Merlin
next_review: During the dedicated UI design prompt consolidation slice
```

```yaml
id: 2026-05-25-frontend-design-shareable-preview
date: 2026-05-25
discipline: frontend-design
status: adopted
source: local frontend design review workflow
source_url: local Discord discussion
source_ref: 2026-05-25 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: frontend-design/SKILL.md; frontend-design/PROVENANCE.md; project-kickoff/phases/phase-2-design.md; methodology/disciplines/project-kickoff.md; README.md
influence_type: behavioral
summary: Frontend design variants need shareable preview URLs so the user can review them from another computer.
local_adaptation: Added a shareable-preview requirement with project-preview or Cloudflare Pages preference, safe temporary tunnel fallback by approval, and screenshots/video only as fallback when remote preview is blocked.
rationale: Localhost-only previews make design review impractical when the reviewer is not on the same machine.
credit_note: Local workflow decision from the user.
reviewer: Merlin
next_review: During the dedicated frontend-design/UI design slice
```

```yaml
id: 2026-05-25-frontend-design-split
date: 2026-05-25
discipline: project-kickoff
status: adopted
source: local taxonomy review after project-kickoff adaptation
source_url: local Discord discussion
source_ref: 2026-05-25 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: frontend-design/SKILL.md; frontend-design/PROVENANCE.md; project-kickoff/SKILL.md; project-kickoff/phases/phase-2-design.md; project-kickoff/PROVENANCE.md; methodology/disciplines/project-kickoff.md; README.md
influence_type: structural
summary: Visual frontend design should be a separate skill that project kickoff routes to only when a project has a visual frontend.
local_adaptation: Created frontend-design for divergent visual variants, visual thesis, browser review, structured feedback, and approved frontend artifacts; reduced kickoff's web design phase to routing and handoff.
rationale: Project kickoff must handle projects with and without visual frontends. Keeping GStack-style design-shotgun behavior in a separate skill avoids loading frontend machinery for bot/backend/API projects.
credit_note: Local workflow decision from the user.
reviewer: Merlin
next_review: During the dedicated frontend-design/UI design slice
```

```yaml
id: 2026-05-25-project-kickoff-boundary
date: 2026-05-25
discipline: project-kickoff
status: adopted
source: local project lifecycle boundary after external-source comparison
source_url: local Discord discussion
source_ref: 2026-05-25 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: project-kickoff/SKILL.md; project-kickoff/phases/phase-1-brief.md; project-kickoff/phases/phase-2-design.md; project-kickoff/phases/phase-2-design-discord.md; project-kickoff/phases/phase-3-planning.md; frontend-design/SKILL.md; project-kickoff/PROVENANCE.md; methodology/disciplines/project-kickoff.md
influence_type: structural
summary: Project kickoff should shape product/design/plan artifacts and hand off to project-manager, not directly to implementation.
local_adaptation: Added ownership boundaries, split frontend design into its own skill, removed hard-coded model handoff, and made Phase 3 produce guardrails with stable work-unit IDs for downstream issue decomposition.
rationale: Project-manager now owns readiness, test planning, issue decomposition, and implementation routing; direct kickoff-to-implementation bypassed that safety layer.
credit_note: Local workflow refinement by the user and Merlin.
reviewer: Merlin
next_review: After the first real project kickoff uses the revised flow
```

```yaml
id: 2026-05-25-project-kickoff-design-variants
date: 2026-05-25
discipline: project-kickoff
status: adapted
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: design-shotgun/SKILL.md; design-html/SKILL.md; plan-design-review/SKILL.md
license: MIT
local_target: frontend-design/SKILL.md; frontend-design/PROVENANCE.md; project-kickoff/phases/phase-2-design.md; project-kickoff/phases/phase-2-design-discord.md; project-kickoff/PROVENANCE.md
influence_type: behavioral
summary: Frontend design variants should diverge materially, collect structured feedback, and confirm interpretation before final approval.
local_adaptation: Created frontend-design with design context detection, thesis checkpoints, anti-convergence rules, browser review, and structured keep/change/reject/direction feedback; kickoff routes visual frontend projects to it.
rationale: Competing designs only help if they reveal real product/taste tradeoffs rather than cosmetic alternatives.
credit_note: Adapted from GStack design-shotgun and design-review patterns.
reviewer: Merlin
next_review: When UI design prompt receives its dedicated slice
```

```yaml
id: 2026-05-25-project-kickoff-guardrail-plans
date: 2026-05-25
discipline: project-kickoff
status: adapted
source: Compound Engineering
source_url: https://github.com/everyinc/compound-engineering-plugin
source_ref: 5297a9440fa009822ceef8052b9e644e782281e1
source_path: docs/skills/ce-frontend-design.md; docs/skills/ce-plan.md
license: MIT
local_target: frontend-design/SKILL.md; project-kickoff/phases/phase-2-design.md; project-kickoff/phases/phase-3-planning.md; project-kickoff/PROVENANCE.md
influence_type: structural
summary: Kickoff should use visual-thesis-first design and guardrail-style implementation plans.
local_adaptation: Routed frontend context detection and visual thesis/content/interaction checkpoints into frontend-design; kept stable U-ID work units, setup/readiness, test strategy, and issue decomposition notes in kickoff planning.
rationale: Plans should stay portable for project-manager and implementers instead of baking stale code-level choreography into kickoff.
credit_note: Adapted from Compound Engineering frontend design and ce-plan guidance.
reviewer: Merlin
next_review: After project-manager consumes a kickoff PLAN.md into issues
```

```yaml
id: 2026-05-25-project-kickoff-question-discipline
date: 2026-05-25
discipline: project-kickoff
status: inspired
source: Matt Pocock Skills; SuperPowers
source_url: https://github.com/mattpocock/skills; https://github.com/obra/superpowers
source_ref: b8be62ffacb0118fa3eaa29a0923c87c8c11985c; f2cbfbefebbfef77321e4c9abc9e949826bea9d7
source_path: skills/engineering/grill-with-docs/SKILL.md; skills/writing-plans/SKILL.md; skills/subagent-driven-development/SKILL.md
license: MIT
local_target: project-kickoff/SKILL.md; project-kickoff/phases/phase-1-brief.md; project-kickoff/phases/phase-3-planning.md; project-kickoff/PROVENANCE.md
influence_type: behavioral
summary: Kickoff should resolve discoverable context itself, sharpen fuzzy terms, and give subagents bounded artifact paths and outputs.
local_adaptation: Phase 1 now asks only blocking questions with recommended defaults; subagent guidance passes file paths and expected output instead of broad inherited context.
rationale: The user should steer product/taste decisions, not answer questions the agent can resolve by reading existing artifacts.
credit_note: Inspired by Matt Pocock's grilling/domain-language discipline and SuperPowers subagent scope discipline.
reviewer: Merlin
next_review: When agent orchestration and delegation receives its dedicated slice
```

```yaml
id: 2026-05-29-hallmark-design-guidance
date: 2026-05-29
discipline: frontend-design
status: adapted
source: Nutlope Hallmark
source_url: https://github.com/Nutlope/hallmark
source_ref: 39fe438bf930b040c7a60350d18a0e3b54a24a5a
source_path: skills/hallmark/SKILL.md; skills/hallmark/references/macrostructures.md; skills/hallmark/references/study.md; skills/hallmark/references/design-md.md; skills/hallmark/references/slop-test.md
license: MIT
local_target: frontend-design/SKILL.md; frontend-design/PROVENANCE.md; design-prompt-export/SKILL.md; project-kickoff/phases/phase-2-design.md; documentation-handoff/SKILL.md; developing-web-projects/SKILL.md
influence_type: behavioral
summary: Frontend design guidance should choose macrostructure before styling, extract design DNA from references, reject common AI-design defaults, and preserve the resulting design thesis in DESIGN.md.
local_adaptation: Added page/app-shape grammar, anti-AI-design gates, reference-study extraction, stronger DESIGN.md expectations, and better prompt defaults without importing Hallmark runtime text or repo structure.
rationale: The repo needed stronger taste and structure guidance for design work, but the runtime skills must stay concise and repo-native rather than becoming a vendored Hallmark clone.
credit_note: Selectively adapted from Nutlope Hallmark's design-direction machinery.
reviewer: Merlin
next_review: When the frontend-design and design-prompt-export skills are next reviewed
```

```yaml
id: 2026-05-29-design-prompt-export-consolidation
date: 2026-05-29
discipline: frontend-design
status: adopted
source: local ui-design-prompt skill
source_url: local file
source_ref: feat/hallmark-design-guidance
source_path: ui-design-prompt/SKILL.md
license: repository-local material
local_target: frontend-design/SKILL.md; design-prompt-export/SKILL.md; frontend-design/PROVENANCE.md; README.md; methodology/DISCIPLINES.md
influence_type: structural
summary: Frontend design should have one primary workflow owner; prompt generation remains useful only as an export/helper path.
local_adaptation: Moved TC-EBC input framing into frontend-design and renamed/narrowed ui-design-prompt to design-prompt-export for exporting approved UI direction into prompts for external generators or one-off design workers.
rationale: Keeping two broad UI-design entrypoints caused routing ambiguity. The project workflow needs frontend-design, while prompt artifacts are only occasional downstream/export outputs.
credit_note: Local taxonomy decision from Ronald and Merlin.
reviewer: Merlin
next_review: After PR #18 is merged and the next skill-maintenance cleanup runs
```

```yaml
id: 2026-05-24-testing-skills-hardening
date: 2026-05-24
discipline: testing-and-qa
status: superseded
source: local follow-up review after testing methodology merge
source_url: local Discord discussion
source_ref: 2026-05-24 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: e2e-playwright/SKILL.md; unit-vitest/SKILL.md; test-ci-policy/SKILL.md; e2e-playwright/PROVENANCE.md; unit-vitest/PROVENANCE.md; test-ci-policy/PROVENANCE.md; methodology/disciplines/testing-and-qa.md
influence_type: structural
summary: The concrete E2E, unit, and policy skills should align with the merged testing model before moving to non-testing disciplines.
local_adaptation: Added safe auth/fixture/setup-blocker guidance to E2E, behavior-focused public-contract guidance to unit tests, and superseded the broad coverage-enforcement skill with a narrower test-ci-policy skill.
rationale: The high-level testing methodology is only useful if the concrete test-writing skills carry the same boundaries and the project-wide enforcement policy does not duplicate them.
credit_note: Local workflow refinement from the user.
reviewer: Merlin
next_review: After the guide-level E2E and unit references are exercised on real projects
```

```yaml
id: 2026-05-25-testing-policy-taxonomy
date: 2026-05-25
discipline: testing-and-qa
status: superseded
source: local taxonomy review informed by the four external-source comparison
source_url: local Discord discussion
source_ref: 2026-05-25 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: test-ci-policy/SKILL.md; test-ci-policy/PROVENANCE.md; developing-web-projects/SKILL.md; methodology/disciplines/testing-and-qa.md
influence_type: structural
summary: The old enforcing-test-coverage-vitest-playwright skill was too broad and duplicated the actual test owner skills.
local_adaptation: Replaced it with test-ci-policy, a narrow skill for scripts, CI entrypoints, coverage thresholds, local/CI parity, Playwright artifacts, and enforcement review.
rationale: External-source comparison favored clear ownership boundaries: plans own intent, orchestrators own execution, unit/E2E skills own test content, browser QA owns browser evidence, and policy owns only the enforcement layer.
credit_note: Local workflow decision from the user.
reviewer: Merlin
next_review: After using the policy skill on a new project setup or CI audit
```

```yaml
id: 2026-05-24-testing-qa-auth-readiness
date: 2026-05-24
discipline: testing-and-qa
status: adopted
source: local project lifecycle and browser QA decisions
source_url: local Discord discussion
source_ref: 2026-05-24 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: test-planning/SKILL.md; testing-orchestrator/SKILL.md; test-planning/PROVENANCE.md; testing-orchestrator/PROVENANCE.md; methodology/disciplines/testing-and-qa.md
influence_type: structural
summary: Testing strategy must plan browser-QA scope, safe auth, seed data, fixtures, CI, and blocked coverage before feature issues depend on them.
local_adaptation: Added auth/test-data/browser-QA/CI sections to TEST_PLAN expectations and added readiness checks to the testing orchestrator workflow.
rationale: Full QA and durable tests are not possible if protected flows, fixtures, or preview commands are discovered as blockers only after implementation.
credit_note: Local testing policy decision from the user and prior PR #7/#8 outcomes.
reviewer: Merlin
next_review: When e2e-playwright and unit-vitest receive their own focused pass
```

```yaml
id: 2026-05-24-testing-qa-flexible-e2e-roles
date: 2026-05-24
discipline: testing-and-qa
status: adapted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/engineering/tdd/SKILL.md
license: MIT
local_target: testing-orchestrator/SKILL.md; testing-orchestrator/PROVENANCE.md
influence_type: behavioral
summary: Testing should move in vertical behavior slices rather than mandatory horizontal phases.
local_adaptation: Kept the Playwright planner/generator/healer roles for durable scenario generation, but stopped requiring the full sequence for tiny issue-local changes where one focused failing test is enough.
rationale: A rigid full E2E role pipeline can add ceremony and delay feedback; vertical slices preserve discipline while keeping the loop tight.
credit_note: Adapted from Matt Pocock's TDD guidance.
reviewer: Merlin
next_review: After several issue implementations exercise the lighter path
```

```yaml
id: 2026-05-24-project-manager-testable-readiness
date: 2026-05-24
discipline: project-lifecycle-monitoring
status: adopted
source: local project lifecycle discussion
source_url: local Discord discussion
source_ref: 2026-05-24 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: project-manager/SKILL.md; project-manager/PROVENANCE.md; methodology/disciplines/project-lifecycle-monitoring.md
influence_type: structural
summary: Project management should prevent QA and auth blockers by ensuring project setup is testable before feature issues depend on it.
local_adaptation: Added a project-readiness gate for commands, CI, seed data, safe auth paths, browser-QA access, and durable handoff state; issue decomposition now includes browser-QA scope and test-data prerequisites.
rationale: Browser QA and implementation can only stay reliable when project setup creates a safe verification path up front.
credit_note: Local lifecycle policy decision from the user.
reviewer: Merlin
next_review: When test-planning and testing-orchestrator receive their deeper pass
```

```yaml
id: 2026-05-24-browser-qa-controlled-profile
date: 2026-05-24
discipline: browser-qa
status: adopted
source: local user QA workflow decision
source_url: local Discord discussion
source_ref: 2026-05-24 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: browser-qa/SKILL.md; browser-qa/PROVENANCE.md
influence_type: behavioral
summary: Browser QA should default to the active agent's own controlled browser profile unless instructed otherwise.
local_adaptation: Added setup guidance to use the agent-controlled profile by default and avoid personal or project-specific profiles unless explicitly requested.
rationale: Automated browser QA needs a profile the agent can control reliably; switching to other profiles can break flows through missing extensions, permissions, or private state.
credit_note: Local QA policy decision from the user.
reviewer: Merlin
next_review: When browser tooling adds first-class multi-profile support
```

```yaml
id: 2026-05-23-browser-qa-implementation-testability
date: 2026-05-23
discipline: browser-qa
status: adopted
source: Local ai-skills implementation lifecycle review
source_url: local repository
source_ref: PR #7 review on 2026-05-23
source_path: implement-issue/SKILL.md; browser-qa/SKILL.md
license: repository-local guidance
local_target: implement-issue/SKILL.md; implement-issue/PROVENANCE.md; browser-qa/SKILL.md
influence_type: structural
summary: Implementation must make user-visible web features browser-QA-able, including protected authenticated flows.
local_adaptation: Added QA access to implementation intake, vertical slices, verification gates, merge criteria, and stop conditions. Missing safe auth setup for changed protected flows is now an implementation blocker before merge.
rationale: The user clarified that QA blockers should be prevented while building testable features, not merely discovered after the fact by browser QA.
credit_note: Internal workflow refinement from the user's review of the browser QA adaptation.
reviewer: Merlin
next_review: When project-manager or project-kickoff defines standard project setup requirements
```

```yaml
id: 2026-05-23-browser-qa-auth-blockers
date: 2026-05-23
discipline: browser-qa
status: adapted
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: qa/SKILL.md
license: MIT
local_target: browser-qa/SKILL.md
influence_type: behavioral
summary: Browser QA for protected areas requires an explicit auth path; CAPTCHA, login, and missing test data can block meaningful coverage.
local_adaptation: Added an authenticated-QA hierarchy: documented non-production test accounts or seeded users first, approved secret stores only, ignored local storage state when supported, production-disabled dev auth paths only when documented, and explicit QA infrastructure blockers when no safe auth path exists.
rationale: The user identified auth as a practical blocker for full QA; making it a browser-qa rule prevents silent partial coverage and points project setup toward reusable test accounts or fixtures.
credit_note: Adapted from GStack's browser QA authentication/blocker handling and localized to local safety rules.
reviewer: Merlin
next_review: When project setup skills define standard seeded users or preview auth conventions
```

```yaml
id: 2026-05-23-browser-qa-gstack-browser-first
date: 2026-05-23
discipline: browser-qa
status: adapted
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: qa/SKILL.md
license: MIT
local_target: browser-qa/SKILL.md
influence_type: behavioral
summary: Browser QA should actually exercise the app in a browser, scale by mode, check console/responsive/user flows, and report defects with evidence.
local_adaptation: Created a focused browser-qa skill with quick, focused, post-merge, and full modes; defect evidence and P0-P3 priority; and explicit output shape.
rationale: The user identified scattered browser/post-merge QA references in implement-issue; a dedicated skill provides clearer ownership without bloating the implementation workflow.
credit_note: Adapted from GStack's browser-first QA workflow, with GStack runtime machinery removed.
reviewer: Merlin
next_review: After the skill has been used on several web PRs
```

```yaml
id: 2026-05-23-browser-qa-gstack-heavy-runtime
date: 2026-05-23
discipline: browser-qa
status: rejected
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: qa/SKILL.md
license: MIT
local_target: browser-qa/SKILL.md
influence_type: negative-example
summary: GStack combines QA, auto-fixing, per-fix commits, health scoring, telemetry, setup checks, persistent reports, and test-framework bootstrap in one large workflow.
local_adaptation: Rejected those mechanics for default ai-skills behavior; kept only lightweight browser verification, triage, and reporting.
rationale: The user's workflow needs a smart browser QA specialist, not another broad lifecycle owner or runtime-specific system.
credit_note: Reviewed GStack QA and intentionally did not adopt its heavier runtime and report machinery.
reviewer: Merlin
next_review: Revisit only if the user wants formal QA reports or health scoring as a productized workflow
```

```yaml
id: 2026-05-23-browser-qa-implement-issue-specialist
date: 2026-05-23
discipline: browser-qa
status: adopted
source: Local ai-skills implementation lifecycle review
source_url: local repository
source_ref: PR #6 merged 2026-05-23
source_path: implement-issue/SKILL.md
license: repository-local guidance
local_target: implement-issue/SKILL.md; implement-issue/PROVENANCE.md
influence_type: structural
summary: The implementation workflow should call a browser QA specialist instead of defining vague browser/post-merge QA inline.
local_adaptation: Updated implement-issue to reference [[browser-qa]] for user-visible browser checks, repeated UI/routing verification, and post-merge QA.
rationale: This preserves implement-issue as one-issue execution while giving QA a clear owner and reducing inline workflow bloat.
credit_note: Internal refinement prompted by the user's review of PR #6.
reviewer: Merlin
next_review: When project-manager and testing-orchestrator are revisited
```

```yaml
id: 2026-05-23-implementation-superpowers-delegation
date: 2026-05-23
discipline: implementation-lifecycle
status: adapted
source: SuperPowers
source_url: https://github.com/obra/superpowers
source_ref: f2cbfbefebbfef77321e4c9abc9e949826bea9d7
source_path: skills/subagent-driven-development/SKILL.md; skills/subagent-driven-development/implementer-prompt.md
license: MIT
local_target: implement-issue/SKILL.md
influence_type: behavioral
summary: Delegated implementation should include explicit context, clear write scope, escalation statuses, and review before completion.
local_adaptation: Added Vectrix-first delegation guidance and DONE/DONE_WITH_CONCERNS/NEEDS_CONTEXT/BLOCKED status handling to the implement-issue skill.
rationale: The user's workflow uses multiple agents, but fresh agents need bounded context and explicit escalation rather than inherited assumptions.
credit_note: Adapted from SuperPowers subagent-driven development.
reviewer: Merlin
next_review: When OpenClaw delegation semantics or Vectrix ownership changes
```

```yaml
id: 2026-05-23-implementation-matt-vertical-tdd
date: 2026-05-23
discipline: implementation-lifecycle
status: adopted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/engineering/tdd/SKILL.md
license: MIT
local_target: implement-issue/SKILL.md; testing-orchestrator/SKILL.md
influence_type: behavioral
summary: TDD should proceed in vertical behavior slices through public interfaces, not horizontal all-tests-then-all-code batches.
local_adaptation: Added vertical behavior-first slices to the issue implementation workflow and outside-in testing workflow.
rationale: The approach preserves outside-in discipline while keeping each implementation slice small and learnable.
credit_note: Inspired by Matt Pocock's TDD skill, adapted for ai-skills.
reviewer: Merlin
next_review: After several implement-issue PRs exercise this workflow
```

```yaml
id: 2026-05-23-implementation-compound-guardrails
date: 2026-05-23
discipline: implementation-lifecycle
status: adapted
source: Compound Engineering
source_url: https://github.com/everyinc/compound-engineering-plugin
source_ref: 5297a9440fa009822ceef8052b9e644e782281e1
source_path: docs/skills/ce-plan.md
license: MIT
local_target: project-manager/SKILL.md; implement-issue/SKILL.md
influence_type: structural
summary: Plans should capture guardrails, decisions, scope, risks, units, and tests without pre-writing stale implementation choreography.
local_adaptation: Project management issues now describe behavior, dependencies, tests, and affected areas while leaving code-level decisions to the active implementation workflow.
rationale: This keeps plans useful for fresh agents without making them brittle when the codebase shifts.
credit_note: Adapted from Compound Engineering planning guidance.
reviewer: Merlin
next_review: When planning artifacts are evaluated against real project builds
```

```yaml
id: 2026-05-23-implementation-gstack-plan-review
date: 2026-05-23
discipline: implementation-lifecycle
status: adapted
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: autoplan/SKILL.md; plan-ceo-review; plan-design-review; plan-devex-review; plan-eng-review; plan-tune
license: MIT
local_target: project-manager/SKILL.md; methodology/disciplines/implementation-lifecycle.md
influence_type: review-policy
summary: Planning review should surface unresolved decisions, close calls, and cross-functional risk before implementation proceeds.
local_adaptation: Adopted the decision/risk focus into project-manager readiness and discipline review, while rejecting GStack runtime scaffolding.
rationale: The useful part is the planning judgment, not the source's session/runtime machinery.
credit_note: Adapted from GStack plan review patterns.
reviewer: Merlin
next_review: If a dedicated project lifecycle monitoring skill is created
```

```yaml
id: 2026-05-23-implementation-project-manager-boundary
date: 2026-05-23
discipline: implementation-lifecycle
status: adopted
source: local user workflow decision
source_url: local Discord discussion
source_ref: 2026-05-23 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: project-manager/SKILL.md
influence_type: ownership-boundary
summary: Project management should own lifecycle, backlog, dependencies, status, and issue selection, not per-issue code execution.
local_adaptation: Reworked project-manager into the lifecycle owner and made it hand selected issues to implement-issue with compact context.
rationale: The old broad project-manager skill was unused because it overlapped too much with implementation and testing skills.
credit_note: Local policy decision from the user.
reviewer: Merlin
next_review: When project-manager is first used on a real project end to end
```

```yaml
id: 2026-05-23-implementation-remove-codex-alias
date: 2026-05-23
discipline: implementation-lifecycle
status: superseded
source: Local ai-skills implementation workflow
source_url: local repository policy
source_ref: feat/implementation-lifecycle-methodology on 2026-05-23
source_path: codex-implementation-cycle/SKILL.md; implement-issue/SKILL.md
license: repository-local process
local_target: codex-implementation-cycle/SKILL.md; implement-issue/SKILL.md
influence_type: deletion
summary: The old Codex-specific implementation-cycle skill duplicated the newer implement-issue skill.
local_adaptation: Removed codex-implementation-cycle and made implement-issue the canonical active-issue implementation workflow.
rationale: Keeping both would preserve duplicate ownership and stale Codex-specific framing.
credit_note: Local repository cleanup decision from the user and implementing agent.
reviewer: Merlin
next_review: If external tooling still references the old skill name
```

```yaml
id: 2026-05-23-implementation-web-boundary
date: 2026-05-23
discipline: implementation-lifecycle
status: adopted
source: Local skill ownership review
source_url: local repository policy
source_ref: feat/implementation-lifecycle-methodology on 2026-05-23
source_path: developing-web-projects/SKILL.md
license: repository-local process
local_target: developing-web-projects/SKILL.md
influence_type: ownership-boundary
summary: Web project guidance should own architecture and implementation defaults, not issue sequencing or implementation state.
local_adaptation: Added a scope boundary and adjusted the approval checkpoint for approved implement-issue runs.
rationale: Web defaults should constrain implementation, while the implementation workflow should own branch, issue, PR, and QA flow.
credit_note: Local repository ownership clarification.
reviewer: Merlin
next_review: When the web project skill is next exercised inside implement-issue
```

```yaml
id: 2026-05-23-implementation-test-planning-boundary
date: 2026-05-23
discipline: implementation-lifecycle
status: adopted
source: Local skill ownership review and Matt Pocock behavior-first testing
source_url: local repository policy; https://github.com/mattpocock/skills
source_ref: feat/implementation-lifecycle-methodology on 2026-05-23; b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: test-planning/SKILL.md; testing-orchestrator/SKILL.md; skills/engineering/tdd/SKILL.md
license: repository-local process; MIT
local_target: test-planning/SKILL.md; testing-orchestrator/SKILL.md
influence_type: ownership-boundary
summary: Test planning owns strategy and approval gates; active implementation adds issue-local tests in vertical behavior slices.
local_adaptation: Clarified approval boundaries in test-planning and changed testing-orchestrator's outside-in loop to one behavior at a time.
rationale: This keeps high-level test strategy deliberate while allowing approved implementation issues to move without unnecessary pauses.
credit_note: Local ownership clarification with behavior-slice influence from Matt Pocock's TDD skill.
reviewer: Merlin
next_review: During the dedicated test-planning/testing-orchestrator discipline pass
```

```yaml
id: 2026-05-23-implementation-template-adopted-changes
date: 2026-05-23
discipline: external-skill-adaptation
status: adopted
source: local user workflow decision
source_url: local Discord discussion
source_ref: 2026-05-23 #claw-enhance conversation
source_path: external-skill-adaptation/templates/discipline-review.md
license: repository-local decision
local_target: external-skill-adaptation/templates/discipline-review.md; external-skill-adaptation/PROVENANCE.md
influence_type: documentation
summary: The discipline review template should distinguish implemented changes from future recommendations.
local_adaptation: Renamed `Recommended Adaptations` to `Adopted Changes` and directed deferred ideas to rejections/deferrals.
rationale: The old heading was ambiguous once recommendations had already been implemented.
credit_note: Local policy decision from the user.
reviewer: Merlin
next_review: When the next discipline review template change lands
```

```yaml
id: 2026-05-23-code-review-matt-two-axis
date: 2026-05-23
discipline: code-review
status: adopted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/in-progress/review/SKILL.md
license: MIT
local_target: code-review/SKILL.md
influence_type: structural
summary: Split review into spec compliance and standards compliance, with an explicit fixed point and source discovery.
local_adaptation: Adopted as separate review axes for spec compliance, repo standards, and risk/quality inside one local workflow.
rationale: This prevents clean code from passing review when it misses the request, and prevents correct behavior from hiding local-standard violations.
credit_note: Inspired by Matt Pocock's review skill, adapted for ai-skills.
reviewer: Merlin
next_review: When the repo adds automated review harnesses or branch-wide review orchestration
```

```yaml
id: 2026-05-23-code-review-gstack-critical-first
date: 2026-05-23
discipline: code-review
status: adapted
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: review/checklist.md; review/specialists/
license: MIT
local_target: code-review/SKILL.md
influence_type: behavioral
summary: Review critical risks before informational findings and suppress speculative review noise.
local_adaptation: Added a compact critical-first scan and evidence/suppression rules to the local code-review workflow.
rationale: The review skill should bias toward merge-blocking risk and avoid noisy checklist comments.
credit_note: Adapted from GStack's review checklist and specialist review categories.
reviewer: Merlin
next_review: When local code-review output quality is evaluated against real PRs
```

```yaml
id: 2026-05-23-code-review-compound-evidence-gate
date: 2026-05-23
discipline: code-review
status: adapted
source: Compound Engineering
source_url: https://github.com/everyinc/compound-engineering-plugin
source_ref: 5297a9440fa009822ceef8052b9e644e782281e1
source_path: docs/skills/ce-code-review.md; plugins/compound-engineering/skills/ce-code-review/SKILL.md
license: MIT
local_target: code-review/SKILL.md
influence_type: behavioral
summary: Scale review depth with diff risk and drop findings that are not anchored to the actual code.
local_adaptation: Added risk-scaled depth guidance and concrete finding evidence requirements.
rationale: This keeps small reviews lightweight while forcing deeper scrutiny on auth, data, public APIs, migrations, shell execution, and LLM trust boundaries.
credit_note: Inspired by Compound Engineering's confidence-gated review synthesis.
reviewer: Merlin
next_review: When the user decides whether code reviews should use specialist subagents by default
```

```yaml
id: 2026-05-23-code-review-superpowers-independent-review
date: 2026-05-23
discipline: code-review
status: adapted
source: SuperPowers
source_url: https://github.com/obra/superpowers
source_ref: f2cbfbefebbfef77321e4c9abc9e949826bea9d7
source_path: skills/requesting-code-review/SKILL.md; skills/requesting-code-review/code-reviewer.md; skills/subagent-driven-development/spec-reviewer-prompt.md
license: MIT
local_target: code-review/SKILL.md
influence_type: behavioral
summary: Treat review as an independent gate based on the actual diff, not the implementer's report.
local_adaptation: Strengthened preflight source discovery and kept spec compliance as a first-class review step.
rationale: A review that trusts summaries can miss both omitted requirements and unintended behavior.
credit_note: Adapted from SuperPowers code-review and spec-review prompts.
reviewer: Merlin
next_review: When local review workflows decide how often to require subagent review
```

```yaml
id: 2026-05-23-code-review-autofix-rejected
date: 2026-05-23
discipline: code-review
status: rejected
source: GStack and Compound Engineering
source_url: https://github.com/garrytan/gstack; https://github.com/everyinc/compound-engineering-plugin
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; 5297a9440fa009822ceef8052b9e644e782281e1
source_path: review/SKILL.md; docs/skills/ce-code-review.md
license: MIT
local_target: code-review/SKILL.md
influence_type: policy
summary: Review-mode autofix and mode parsing were reviewed and rejected for the generic local code-review skill.
local_adaptation: Preserved the existing rule: do not auto-fix without approval.
rationale: The user asked for review behavior as a quality gate; automatic edits during review blur the contract and can hide reviewer uncertainty.
credit_note: Reviewed but intentionally not adopted.
reviewer: Merlin
next_review: Revisit only if a separate fix-review or auto-remediation skill is created
```

```yaml
id: 2026-05-23-code-review-provenance
date: 2026-05-23
discipline: code-review
status: adopted
source: Local external-skill-adaptation policy
source_url: local repository policy
source_ref: feat/external-skill-adaptation on 2026-05-23
source_path: external-skill-adaptation/SKILL.md
license: repository-local process
local_target: code-review/PROVENANCE.md
influence_type: structural
summary: Material skill changes require a sibling provenance artifact.
local_adaptation: Added code-review/PROVENANCE.md and kept source attribution out of runtime code-review/SKILL.md.
rationale: Provenance is necessary for adaptation review and public explanation, but it should not consume runtime context during code review.
credit_note: Local repository policy.
reviewer: Merlin
next_review: When repository provenance policy changes
```


```yaml
id: 2026-05-22-debugging-matt-feedback-loop
date: 2026-05-22
discipline: debugging
status: adopted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/engineering/diagnose/SKILL.md
license: MIT
local_target: debugging/SKILL.md
influence_type: structural
summary: Build a fast deterministic feedback loop before hypothesizing or fixing.
local_adaptation: Adopted as the local debugging spine: build a fast deterministic repro loop before fixing, then verify with the original repro and a regression guardrail.
rationale: This is the clearest reusable default for non-trivial debugging and fits the approved policy without importing source-specific workflow baggage.
credit_note: Inspired by Matt Pocock's diagnose loop, adapted for ai-skills.
reviewer: Vectrix
next_review: When the repo decides whether adjacent testing skills should inherit the same completion gates
```

```yaml
id: 2026-05-22-debugging-superpowers-root-cause-gate
date: 2026-05-22
discipline: debugging
status: adapted
source: SuperPowers
source_url: https://github.com/obra/superpowers
source_ref: f2cbfbefebbfef77321e4c9abc9e949826bea9d7
source_path: skills/systematic-debugging/SKILL.md
license: MIT
local_target: debugging/SKILL.md
influence_type: behavioral
summary: No fixes without root-cause investigation first; reject multi-fix thrash and skipped repros.
local_adaptation: Adapted into a root-cause-first rule with a trivial-bug fast path, conditional hypothesis surfacing, and a stop-and-ask default after 3 failed fix attempts.
rationale: The source guardrails are valuable, but they needed lighter activation and clearer exceptions to fit normal ai-skills debugging work.
credit_note: Adapted from SuperPowers systematic-debugging guardrails.
reviewer: Vectrix
next_review: When adjacent test-healing skills are aligned with the same stop conditions
```

```yaml
id: 2026-05-22-debugging-superpowers-defense-in-depth
date: 2026-05-22
discipline: debugging
status: adapted
source: SuperPowers
source_url: https://github.com/obra/superpowers
source_ref: f2cbfbefebbfef77321e4c9abc9e949826bea9d7
source_path: skills/systematic-debugging/defense-in-depth.md
license: MIT
local_target: debugging/SKILL.md
influence_type: structural
summary: After finding a real root-cause pattern, consider entry, business, environment, and debug-layer defenses.
local_adaptation: Adapted into conditional defense-in-depth guidance for recurring or high-impact bug classes, auth/security/data-loss/reliability risks, and likely nearby repeats.
rationale: The prevention pattern is useful, but only when the bug class justifies the extra work.
credit_note: Influenced by SuperPowers defense-in-depth validation guidance.
reviewer: Vectrix
next_review: When the repo adds more explicit guidance on choosing regression seams
```

```yaml
id: 2026-05-22-debugging-compound-causal-chain
date: 2026-05-22
discipline: debugging
status: adapted
source: Compound Engineering
source_url: https://github.com/everyinc/compound-engineering-plugin
source_ref: 5297a9440fa009822ceef8052b9e644e782281e1
source_path: docs/skills/ce-debug.md
license: MIT
local_target: debugging/SKILL.md
influence_type: structural
summary: Require a causal-chain explanation, predictions for uncertain links, and an assumption audit before a non-trivial fix.
local_adaptation: Adapted into lightweight rules for targeted hypotheses, deliberate probes, correct-seam fixes, and explicit stop-and-ask behavior after repeated failed attempts.
rationale: The causal-chain discipline helps on hard bugs, but the local version keeps it optional for trivial fixes and avoids the source's heavier workflow machinery.
credit_note: Inspired by Compound Engineering's ce-debug investigation model.
reviewer: Vectrix
next_review: When the repo decides whether to require more explicit causal-chain writeups for production incidents
```

```yaml
id: 2026-05-22-debugging-gstack-debug-workflow-overhead
date: 2026-05-22
discipline: debugging
status: rejected
source: GStack
source_url: https://github.com/garrytan/gstack
source_ref: 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c
source_path: investigate/SKILL.md; qa/SKILL.md
license: MIT
local_target: generic debugging discipline
influence_type: comparison-only
summary: Clean-tree requirements, per-fix commit loops, telemetry/learnings hooks, and browser-QA artifact rules were reviewed for possible generic debugging adoption.
local_adaptation: None; only the investigation-first and evidence habits remain candidates.
rationale: These behaviors are too tied to GStack's own runtime, storage, and QA workflow to make sense as default ai-skills debugging rules.
credit_note: Reviewed GStack for debugging ideas; rejected its heavier workflow overhead for ai-skills.
reviewer: Vectrix
next_review: Revisit only if the user wants a browser-first QA/debugging discipline
```

```yaml
id: 2026-05-23-skill-review-claude-official-guidance
date: 2026-05-23
discipline: skill-review
status: adopted
source: Claude Agent Skills Documentation and Agent Skills Open Standard
source_url: https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices
source_ref: live documentation retrieved 2026-05-23
source_path: Claude Code skills docs; Claude skill authoring best practices; Claude.ai skills docs; agentskills.io overview/spec/evaluation docs
license: public documentation; guidance only
local_target: skill-review/SKILL.md
influence_type: structural
summary: Review skills according to model-facing activation, concise runtime context, progressive disclosure, focused workflows, and realistic behavior testing.
local_adaptation: Adopted as the top-level review order for activation, context value, progressive disclosure, instruction freedom, safety, and realistic prompt probes.
rationale: Claude and the Agent Skills standard are the highest-trust sources for how skill metadata and runtime bodies are consumed by models.
credit_note: Based on official Claude/Agent Skills authoring and evaluation guidance.
reviewer: Merlin
next_review: When official Claude or Agent Skills guidance changes materially
```

```yaml
id: 2026-05-23-skill-review-codex-skill-creator
date: 2026-05-23
discipline: skill-review
status: adopted
source: Codex system skill-creator
source_url: local Codex system skill
source_ref: local file reviewed 2026-05-23
source_path: /Users/merlin/.openclaw/agents/main/agent/codex-home/skills/.system/skill-creator/SKILL.md
license: local system-provided instructions; guidance only
local_target: skill-review/SKILL.md
influence_type: behavioral
summary: Treat context as scarce, assume Codex is already capable, match instruction specificity to task fragility, and protect validation integrity.
local_adaptation: Adopted as context-value review, instruction-freedom review, validation prompt hygiene, and the rule against expanding skills just to satisfy checklists.
rationale: This is Codex's own guidance for creating skills Codex can discover and use reliably.
credit_note: Adapted from the local Codex system skill-creator guidance.
reviewer: Merlin
next_review: When the Codex system skill-creator changes materially
```

```yaml
id: 2026-05-23-skill-review-provenance-placement
date: 2026-05-23
discipline: skill-review
status: adapted
source: Codex system skill-creator plus local external-skill-adaptation policy
source_url: local Codex system skill and local repository policy
source_ref: local files reviewed 2026-05-23
source_path: skill-creator/SKILL.md; external-skill-adaptation/SKILL.md
license: mixed local guidance
local_target: skill-review/SKILL.md; skill-review/PROVENANCE.md
influence_type: structural
summary: Avoid extraneous runtime files while preserving required adaptation provenance outside SKILL.md.
local_adaptation: Created skill-level `PROVENANCE.md`, but kept all attribution and rebuild notes out of the runtime skill text.
rationale: Provenance is necessary for this repository's adaptation workflow, but it does not help the model perform skill review during activation.
credit_note: Local adaptation of Codex file-hygiene guidance to ai-skills provenance requirements.
reviewer: Merlin
next_review: When repository provenance policy changes
```

```yaml
id: 2026-05-23-skill-review-community-verdict-shape
date: 2026-05-23
discipline: skill-review
status: adapted
source: Community skill review tools
source_url: https://skillstore.io/skills/softaworks-skill-judge
source_ref: live web pages retrieved 2026-05-23
source_path: skill-judge summaries; review-skill summary; skill-validator repository summary
license: mixed/marketplace sources; comparison only
local_target: skill-review/SKILL.md
influence_type: output-shape
summary: Use severity tiers and a categorical verdict to make skill review findings actionable.
local_adaptation: Adopted Critical/Important/Polish severities and PASS/NEEDS WORK/FAIL verdicts while rejecting default numeric scoring.
rationale: Severity and verdicts help actionability; numeric scoring risks false precision and checklist gaming.
credit_note: Inspired by community skill-review tools, subordinated to official Claude/Codex guidance.
reviewer: Merlin
next_review: If the repo adds an automated skill validator or eval harness
```

```yaml
id: 2026-05-23-skill-review-local-wiki-links
date: 2026-05-23
discipline: skill-review
status: adopted
source: local user integration decision
source_url: local Discord discussion
source_ref: 2026-05-23 #claw-enhance conversation
source_path: n/a
license: repository-local decision
local_target: skill-review/SKILL.md
influence_type: behavioral
summary: Do not flag `[[skill-name]]` references between local skills during skill review.
local_adaptation: Added a review exception for local wiki-style skill references because this repository's skills are designed to work together.
rationale: Treating these links as portability defects creates false positives and pushes the repo toward isolated skills, which is not the intended design.
credit_note: Local policy decision from the user.
reviewer: Merlin
next_review: If the repo changes how skills reference each other
```

```yaml
id: 2026-05-23-external-skill-adaptation-review-gate
date: 2026-05-23
discipline: external-skill-adaptation
status: adopted
source: Skill Review discipline and local user workflow decision
source_url: local repository skill-review workflow
source_ref: feat/external-skill-adaptation as of 2026-05-23
source_path: skill-review/SKILL.md; external-skill-adaptation/SKILL.md
license: repository-local decision
local_target: external-skill-adaptation/SKILL.md
influence_type: workflow
summary: End every created or changed runtime skill with a skill-review pass.
local_adaptation: Added a final `[[skill-review]]` gate to the external skill adaptation workflow and discipline-review template.
rationale: Skill adaptation should not finish before checking trigger accuracy, context cost, progressive disclosure, safety, and behavior.
credit_note: Local policy decision from the user, implemented via the new skill-review discipline.
reviewer: Merlin
next_review: After the next full discipline adaptation pass exercises the new gate
```

```yaml
id: 2026-05-23-debugging-trigger-dedup
date: 2026-05-23
discipline: debugging
status: adapted
source: Skill Review discipline
source_url: local repository skill-review workflow
source_ref: feat/external-skill-adaptation as of 2026-05-23
source_path: skill-review/SKILL.md; debugging/SKILL.md
license: repository-local decision
local_target: debugging/SKILL.md
influence_type: context-hygiene
summary: Remove redundant post-load trigger guidance from the debugging runtime skill.
local_adaptation: Deleted the loaded-body "Use this skill when" section because the frontmatter description already carries trigger guidance.
rationale: Once a skill is loaded, duplicate activation guidance spends context without improving debugging behavior.
credit_note: Follow-up from the first skill-review pass on debugging.
reviewer: Merlin
next_review: When debugging trigger behavior is next revised
```

```yaml
id: 2026-05-26-gh-pipeline-owner-skill
date: 2026-05-26
discipline: github-issue-automation
status: adapted
source: Local OpenClaw gh-pipeline skill plus external orchestration sources
source_url: local workspace skill; https://github.com/obra/superpowers; https://github.com/everyinc/compound-engineering-plugin; https://github.com/garrytan/gstack; https://github.com/mattpocock/skills
source_ref: local file reviewed 2026-05-26; SuperPowers f2cbfbefebbfef77321e4c9abc9e949826bea9d7; Compound 5297a9440fa009822ceef8052b9e644e782281e1; GStack 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; Matt Pocock b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: /Users/merlin/.openclaw/workspace-main/skills/gh-pipeline/SKILL.md; skills/subagent-driven-development/SKILL.md; skills/requesting-code-review/SKILL.md; plugins/compound-engineering/skills/ce-compound/SKILL.md; review/SKILL.md; skills/engineering/tdd/SKILL.md
license: mixed local guidance and MIT sources
local_target: gh-pipeline/SKILL.md
influence_type: structural
summary: Add a dedicated owner for label-driven GitHub issue automation with build, test, review, fix, blocked, failed, and approved states.
local_adaptation: Adapted the local pipeline labels and guard rails into a concise repository skill that routes stage work to project-manager, implement-issue, testing-orchestrator, code-review, and agent-delegation instead of duplicating their workflows.
rationale: The repository now has separate lifecycle owner skills; gh-pipeline should coordinate durable GitHub state and recovery without becoming another implementation playbook.
credit_note: Adapted from the local OpenClaw gh-pipeline skill and calibrated against external agent orchestration/review guidance.
reviewer: Merlin
next_review: When an actual orchestrator script or cron config is added
```

```yaml
id: 2026-05-26-gh-pipeline-readme-pointer
date: 2026-05-26
discipline: github-issue-automation
status: adopted
source: Local repository taxonomy decision
source_url: local repository
source_ref: feat/gh-pipeline-adaptation
source_path: README.md; gh-pipeline/SKILL.md
license: repository-local decision
local_target: README.md
influence_type: documentation
summary: Document gh-pipeline as the GitHub label automation owner in the repository overview.
local_adaptation: Added a short README pointer next to the existing project lifecycle and agent-delegation skill descriptions.
rationale: The top-level README should show where label automation fits without making it look like a replacement for project-manager or implement-issue.
credit_note: Local taxonomy update.
reviewer: Merlin
next_review: During final taxonomy cleanup
```

```yaml
id: 2026-05-26-documentation-handoff-owner-skill
date: 2026-05-26
discipline: documentation-and-handoff
status: adapted
source: Local lifecycle skills plus external planning, evidence, and handoff guidance
source_url: local repository skills; https://github.com/everyinc/compound-engineering-plugin; https://github.com/obra/superpowers; https://github.com/garrytan/gstack; https://github.com/mattpocock/skills
source_ref: feat/documentation-handoff-adaptation; Compound 5297a9440fa009822ceef8052b9e644e782281e1; SuperPowers f2cbfbefebbfef77321e4c9abc9e949826bea9d7; GStack 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; Matt Pocock b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: project-kickoff/SKILL.md; project-manager/SKILL.md; implement-issue/SKILL.md; developing-web-projects/SKILL.md; docs/skills/ce-plan.md; docs/skills/ce-resolve-pr-feedback.md; skills/writing-plans/SKILL.md; skills/executing-plans/SKILL.md; qa/SKILL.md; skills/engineering/grill-with-docs/SKILL.md
license: mixed local guidance and MIT sources
local_target: documentation-handoff/SKILL.md; project-manager/SKILL.md; implement-issue/SKILL.md; project-kickoff/SKILL.md; developing-web-projects/SKILL.md
influence_type: structural
summary: Create a shared owner for durable documentation, continuation state, decisions, PR/issue handoffs, blockers, and recovery summaries.
local_adaptation: Consolidated scattered documentation and handoff mechanics into documentation-handoff while keeping product, implementation, testing, and review decisions in their existing owner skills.
rationale: Fresh sessions and agent handoffs fail when state lives only in chat or duplicated workflow fragments; a focused owner skill keeps docs recoverable without making every small task ceremonial.
credit_note: Adapted from local lifecycle needs and external planning, evidence, and handoff guidance.
reviewer: Merlin
next_review: After the first real project uses documentation-handoff through kickoff, implementation, and PR recovery
```

```yaml
id: 2026-05-27-research-discovery-folded-into-kickoff
date: 2026-05-27
discipline: research-and-discovery
status: adapted
source: Local research skills plus external research, ideation, and question-discipline sources
source_url: local workspace skills; https://github.com/everyinc/compound-engineering-plugin; https://github.com/garrytan/gstack; https://github.com/obra/superpowers; https://github.com/mattpocock/skills
source_ref: local files reviewed 2026-05-27; Compound 5297a9440fa009822ceef8052b9e644e782281e1; GStack 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; SuperPowers f2cbfbefebbfef77321e4c9abc9e949826bea9d7; Matt Pocock b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: /Users/merlin/.openclaw/workspace-main/skills/last30days/SKILL.md; /Users/merlin/.openclaw/workspace-main/skills/deep-research/SKILL.md; plugins/compound-engineering/skills/ce-ideate/SKILL.md; plugins/compound-engineering/agents/ce-web-researcher.md; plugins/compound-engineering/agents/ce-repo-research-analyst.md; investigate/SKILL.md; learn/SKILL.md; skills/brainstorming/SKILL.md; skills/engineering/grill-with-docs/SKILL.md
license: mixed local guidance and MIT sources
local_target: project-kickoff/SKILL.md; project-kickoff/phases/phase-1-brief.md; project-manager/SKILL.md; README.md; methodology/DISCIPLINES.md
influence_type: structural
summary: Fold research and discovery into project kickoff instead of creating a standalone research router skill.
local_adaptation: Added kickoff grounding before shaping, with routing across current/social signal, deep reports, repo discovery, memory/session discovery, compact grounding digests, and explicit skip rules. Project-manager received only narrow intake/recovery guidance for refreshing context when it can change backlog or next-work decisions.
rationale: The repeated local pain is weak early project framing, not lack of search tools. Kickoff is where current signal, prior art, competitor checks, repo/memory discovery, and "surprise me" opportunity discovery most affect decisions; a separate runtime skill would mostly duplicate routing already better owned by kickoff.
credit_note: Adapted primarily from Compound Engineering's mode-aware research and digest contract, with GStack prior-learning habits, SuperPowers context-first question discipline, and Matt Pocock domain-language pressure.
reviewer: Merlin
next_review: After the next real project kickoff uses grounding before shaping
```

```yaml
id: 2026-05-27-final-taxonomy-cleanup
date: 2026-05-27
discipline: final-taxonomy-cleanup
status: adopted
source: Local taxonomy review after completed external-source adaptation slices
source_url: local repository
source_ref: feat/external-skill-adaptation after PR #15
source_path: README.md; methodology/DISCIPLINES.md; implement-issue/SKILL.md; implement-issue/PROVENANCE.md; project-kickoff/SKILL.md; project-manager/SKILL.md; test-ci-policy/SKILL.md
license: repository-local decision
local_target: README.md; methodology/DISCIPLINES.md; methodology/disciplines/final-taxonomy-cleanup.md; implement-issue/SKILL.md; implement-issue/PROVENANCE.md
influence_type: structural
summary: Consolidate the final runtime skill taxonomy and remove remaining over-broad or stale ownership language before integration.
local_adaptation: Rewrote the README and discipline map around current workflow owners, folded/deferred disciplines, completed adaptation slices, and rejected/superseded runtime owners. Adjusted implement-issue to discover the repo integration branch instead of hard-coding dev, while still preferring dev when the repo actually uses it.
rationale: The adaptation branch should integrate as a coherent local skill system, not a sequence of source-inspired additions. Final cleanup reduces accidental trigger overlap and avoids creating new skills without clear use cases.
credit_note: Local consolidation decision from Ronald and Merlin after reviewing the completed external-source adaptation work.
reviewer: Merlin
next_review: After the external-skill-adaptation branch is integrated and exercised on a real project
```

```yaml
id: 2026-05-27-skill-maintenance
date: 2026-05-27
discipline: skill-maintenance
status: adapted
source: Steipete Agent Scripts
source_url: https://github.com/steipete/agent-scripts
source_ref: 737040cf3a196b1a11aeb1c1c7508ce721545745
source_path: skills/skill-cleaner/SKILL.md; skills/skill-cleaner/scripts/skill-cleaner.ts
license: MIT
local_target: skill-maintenance/SKILL.md; skill-maintenance/scripts/audit-skills.rb; skill-maintenance/PROVENANCE.md; skill-maintenance/agents/openai.yaml; README.md; methodology/DISCIPLINES.md; methodology/disciplines/skill-maintenance.md; methodology/sources/steipete-agent-scripts.md
influence_type: structural
summary: Add a skill inventory maintenance owner for bloat, body overlap, duplicate names, superseded skills, prompt-budget pressure, and focused cleanup.
local_adaptation: Created skill-maintenance with a local Ruby audit script that scans caller-provided roots and reports counts, long descriptions, body bloat, duplicate names, identical bodies, near-body duplicates, large sections, repeated headings, description overlap, cleanup recommendations, and superseded names by default. The runtime skill then supports explicit cleanup patches for long descriptions, repeated prose, stale docs, and superseded skills while preserving scannable operational lists.
rationale: The external-source adaptation branch added and reshaped many skills. A tool-backed audit plus explicit cleanup mode catches real skill-sprawl problems before integration without turning deletion into an unsafe automatic action.
credit_note: Adapted from Peter Steinberger's skill-cleaner concept and analyzer, with Codex-specific runtime assumptions and automatic delete/disable behavior removed.
reviewer: Merlin
next_review: After the adaptation branch is integrated and the audit/cleanup pass runs against only active installed roots
```

```yaml
id: 2026-05-28-documentation-handoff-adr-support
date: 2026-05-28
discipline: documentation-and-handoff
status: adapted
source: Matt Pocock architecture/documentation guidance plus local lifecycle needs
source_url: https://github.com/mattpocock/skills; local repository
source_ref: Matt Pocock b8be62ffacb0118fa3eaa29a0923c87c8c11985c; feat/skill-maintenance-audit
source_path: skills/engineering/improve-codebase-architecture/SKILL.md; documentation-handoff/SKILL.md; project-kickoff/SKILL.md; project-manager/SKILL.md; implement-issue/SKILL.md
license: mixed local guidance and MIT source
local_target: documentation-handoff/SKILL.md; documentation-handoff/references/adr-template.md; documentation-handoff/PROVENANCE.md; project-kickoff/SKILL.md; project-kickoff/PROVENANCE.md; project-manager/SKILL.md; implement-issue/SKILL.md; README.md; methodology/disciplines/documentation-and-handoff.md
influence_type: structural
summary: Add lightweight Architecture Decision Record support to the documentation-handoff owner skill and hook it into kickoff, project management, and implementation workflows.
local_adaptation: Split broad product, UX, QA, workflow, and non-technical decisions into DECISIONS.md while routing durable technical choices to docs/adr records. Added concise ADR triggers, a short template, project memory intake, issue-decomposition guardrails, and implementation stop/PR reporting rules.
rationale: Significant architecture choices become expensive to rediscover when they live only in chat, plans, or PR comments. ADRs give those decisions a durable, reviewable place without turning routine implementation choices into documentation ceremony.
credit_note: Inspired by Matt Pocock's architecture/documentation pressure and adapted to the local documentation-handoff workflow.
reviewer: Merlin
next_review: After the next project kickoff or implementation creates its first real ADR
```

```yaml
id: 2026-05-29-css-hygiene-owner-skills
date: 2026-05-29
discipline: frontend-design; browser-qa; code-review; developing-web-projects
status: adapted
source: Nutlope Hallmark; GStack; Compound Engineering; Matt Pocock Skills
source_url: https://github.com/Nutlope/hallmark; https://github.com/garrytan/gstack; https://github.com/everyinc/compound-engineering-plugin; https://github.com/mattpocock/skills
source_ref: 39fe438bf930b040c7a60350d18a0e3b54a24a5a; 61c9a20bd2e3a579c3d6184ed2fc95b51a528f7c; 5297a9440fa009822ceef8052b9e644e782281e1; b8be62ffacb0118fa3eaa29a0923c87c8c11985c
source_path: skills/hallmark/SKILL.md; skills/hallmark/references/design-md.md; qa/SKILL.md; docs/skills/ce-debug.md; skills/engineering/grill-with-docs/SKILL.md
license: MIT
local_target: developing-web-projects/SKILL.md; developing-web-projects/PROVENANCE.md; code-review/SKILL.md; code-review/PROVENANCE.md; browser-qa/SKILL.md; browser-qa/PROVENANCE.md; frontend-design/SKILL.md; frontend-design/PROVENANCE.md; methodology/ADAPTATION_LOG.md
influence_type: behavioral
summary: CSS work in vanilla web projects should include pruning and browser-backed verification, not only additive styling.
local_adaptation: Added runtime CSS hygiene rules to developing-web-projects, CSS-specific review checks and severity guidance to code-review, DOM/state/coverage-backed cleanup expectations to browser-qa, and prototype anti-speculation rules plus DESIGN.md preservation guidance to frontend-design.
rationale: AI-generated CSS tends to accumulate dead selectors, stale states, duplicate declarations, and freelanced tokens after iterative edits. The repo needed explicit owner-skill guidance that keeps CSS tied to real markup and actual rendered states.
credit_note: Selectively adapted from Hallmark token discipline, GStack evidence-first QA and defect framing, Compound's hypothesis-before-probe mindset, and Matt Pocock's inspect-before-asking habit.
reviewer: Merlin
next_review: When the web/frontend owner skills are next consolidated or after the next repo-wide skill audit
```

```yaml
id: 2026-06-04-impeccable-hallmark-design-integration
date: 2026-06-04
discipline: frontend-design; browser-qa; code-review
status: adapted
source: Impeccable and Hallmark refresh
source_url: https://github.com/pbakaus/impeccable; https://github.com/Nutlope/hallmark
source_ref: Impeccable 1d5d745823aae7019044e8b0a621af4366dae224; Hallmark df5498f7f64102f559ccd1cb693d95136dd95b97
source_path: .agents/skills/impeccable/SKILL.md; .agents/skills/impeccable/reference/brand.md; .agents/skills/impeccable/reference/product.md; .agents/skills/impeccable/reference/audit.md; .agents/skills/impeccable/reference/critique.md; cli/engine/registry/antipatterns.mjs; skills/hallmark/SKILL.md; skills/hallmark/references/structure.md; skills/hallmark/references/macrostructures.md; skills/hallmark/references/slop-test.md; skills/hallmark/references/verbs/audit.md
license: Apache-2.0 for Impeccable; MIT for Hallmark
local_target: frontend-design/SKILL.md; browser-qa/SKILL.md; code-review/SKILL.md; browser-qa/references/impeccable-detector.md; frontend-design/PROVENANCE.md; browser-qa/PROVENANCE.md; code-review/PROVENANCE.md; methodology/sources/impeccable.md; methodology/sources/hallmark-refresh.md; methodology/disciplines/frontend-design-impeccable-hallmark.md
influence_type: behavioral
summary: Integrate useful design-review, anti-slop, and visual QA guidance from Impeccable and Hallmark into existing owner skills without adding new runtime skills.
local_adaptation: Added frontend pre-flight scans, brand/product register classification, compact design-context checkpoints, component-scope routing, richer macrostructure vocabulary, reference-study safety, honest-copy/fake-chrome/locked-token gates, visual QA viewport and clickable-text checks, optional Impeccable detector evidence, and UI review checks for design-system drift and fake proof.
rationale: The local skill system already owns design, browser QA, and review. Impeccable contributes detector evidence and register framing; Hallmark contributes macrostructure and mobile/design gates. Vendoring either command system would create routing overlap and tool-specific artifacts.
credit_note: Selectively adapted from Paul Bakaus's Impeccable and Nutlope's Hallmark, with command frameworks, live overlays, PRODUCT.md, theme catalogues, and stamp systems rejected for the local workflow.
reviewer: Merlin
next_review: After the next real greenfield website or visual redesign uses frontend-design plus browser-qa under these rules
```

```yaml
id: 2026-06-04-impeccable-hallmark-rejected-runtime-systems
date: 2026-06-04
discipline: frontend-design; browser-qa; code-review
status: rejected
source: Impeccable and Hallmark refresh
source_url: https://github.com/pbakaus/impeccable; https://github.com/Nutlope/hallmark
source_ref: Impeccable 1d5d745823aae7019044e8b0a621af4366dae224; Hallmark df5498f7f64102f559ccd1cb693d95136dd95b97
source_path: .agents/skills/impeccable/SKILL.md; skills/hallmark/SKILL.md; skills/hallmark/references/macrostructures.md; skills/hallmark/references/slop-test.md
license: Apache-2.0 for Impeccable; MIT for Hallmark
local_target: frontend-design/SKILL.md; browser-qa/SKILL.md; code-review/SKILL.md
influence_type: negative-example
summary: Reject wholesale installation of Impeccable or Hallmark command systems, new PRODUCT.md artifacts, Hallmark theme catalogues/stamps, and automatic detector gates as default runtime behavior.
local_adaptation: Useful concepts were folded into existing owner skills instead of adding new runtime skills, tool-specific state, or a parallel command taxonomy.
rationale: The local lifecycle already owns kickoff, design, browser QA, review, and implementation. Vendoring either source would create routing overlap, introduce external tool assumptions, and risk hiding source-specific artifacts inside general projects.
credit_note: Reviewed and intentionally did not adopt the runtime systems from Impeccable and Hallmark.
reviewer: Merlin
next_review: Revisit only if the local skill taxonomy gains a dedicated design-tool integration layer
```

```yaml
id: 2026-06-04-impeccable-hallmark-deferred-tooling
date: 2026-06-04
discipline: browser-qa; frontend-design
status: deferred
source: Impeccable and Hallmark refresh
source_url: https://github.com/pbakaus/impeccable; https://github.com/Nutlope/hallmark
source_ref: Impeccable 1d5d745823aae7019044e8b0a621af4366dae224; Hallmark df5498f7f64102f559ccd1cb693d95136dd95b97
source_path: .agents/skills/impeccable/reference/critique.md; .agents/skills/impeccable/scripts/live*.mjs; skills/hallmark/SKILL.md; skills/hallmark/references/study.md
license: Apache-2.0 for Impeccable; MIT for Hallmark
local_target: browser-qa/references/impeccable-detector.md; frontend-design/SKILL.md
influence_type: comparison-only
summary: Defer live browser overlays, automatic remote package execution, hard detector gates, and source-specific study/live state until a concrete project proves they are worth the safety and workflow cost.
local_adaptation: Detector use is optional and prefers pinned local commands; ad-hoc npm execution requires explicit approval or repo policy. Reference study remains a design-DNA workflow without adopting live overlays or source-specific state.
rationale: Browser injection, remote package execution, and hard detector gates carry more safety and friction than the current local workflow needs.
credit_note: Deferred after comparing Impeccable and Hallmark tooling with OpenClaw browser and repository safety rules.
reviewer: Merlin
next_review: Revisit after a real project needs repeated visual detector runs or browser-overlay iteration
```

```yaml
id: 2026-07-07-design-tokens-gtc-rulebook-adapted
date: 2026-07-07
discipline: design-tokens-css
status: adapted
source: Buninux GTC (article + gtc-tokens repo)
source_url: https://buninux.com/design-tokens; https://github.com/bunind/gtc-tokens
source_ref: article retrieved 2026-07-07; repo bf6c2e4cc526931e9ade3d550425c0013feaa6c2
source_path: article (full); skill/reference.md; skill/SKILL.md (:audit rule pass)
license: MIT (repo); article publicly published
local_target: css-design-tokens/SKILL.md; css-design-tokens/assets/global.css; css-design-tokens/assets/theme.css
influence_type: paraphrased
summary: GTC three-group model, naming taxonomy, component-never-ships-color, varies-by group selection, factual scale keys, classifier discipline, mode rules, and the audit rule pass, translated from DTCG JSON to pure CSS custom properties.
local_adaptation: Dot paths became hyphenated custom properties; DTCG modes became scoped theme-token re-assignment under data-theme; factual px keys hybridized with the local rem rule (px-equivalent names, rem values); audit commands became an always-on checklist section.
rationale: Ronald adopted the GTC model for all future pure-CSS projects; the upstream rulebook is richer and more operational than the article alone, but its JSON runtime does not fit no-build-step CSS.
credit_note: Adapted from the Buninux GTC design token model and the bunind/gtc-tokens rulebook (MIT).
reviewer: Claude (Fable 5), decisions by Ronald
next_review: On a new gtc-tokens release or GTC spec change
```

```yaml
id: 2026-07-07-design-tokens-gtc-skill-rejected-as-is
date: 2026-07-07
discipline: design-tokens-css
status: rejected
source: bunind/gtc-tokens Claude Code skill
source_url: https://github.com/bunind/gtc-tokens
source_ref: bf6c2e4cc526931e9ade3d550425c0013feaa6c2
source_path: skill/SKILL.md; skill/template/; validate.py
license: MIT
local_target: css-design-tokens/SKILL.md
influence_type: negative-example
summary: Do not install the upstream /gtc-tokens skill verbatim; its runtime operates DTCG JSON token files with a Python validator and an interactive command menu.
local_adaptation: Rulebook content was adapted instead (see adapted entry); the JSON pipeline, command menu, and validator were left out.
rationale: Pure-CSS, no-build-step projects have no JSON token files for the skill to operate on, and its triggers would overlap with css-design-tokens.
credit_note: Reviewed and intentionally did not install the gtc-tokens runtime.
reviewer: Claude (Fable 5), decisions by Ronald
next_review: n/a — superseded by the deferred entry for sync tooling
```

```yaml
id: 2026-07-07-design-tokens-gtc-sync-validator-deferred
date: 2026-07-07
discipline: design-tokens-css
status: deferred
source: bunind/gtc-tokens
source_url: https://github.com/bunind/gtc-tokens
source_ref: bf6c2e4cc526931e9ade3d550425c0013feaa6c2
source_path: skill/SKILL.md (:sync); validate.py
license: MIT
local_target: css-design-tokens/
influence_type: comparison-only
summary: Defer the DTCG/Figma JSON sync workflow and a mechanical CSS token validator script.
local_adaptation: The audit is a manual checklist for now; no validator script bundled.
rationale: No current project syncs tokens with Figma/JSON exports; a CSS validator is worth building only if audits become frequent.
credit_note: Sync and validation concepts noted from gtc-tokens for possible future adaptation.
reviewer: Claude (Fable 5), decisions by Ronald
next_review: When a project needs Figma/DTCG token sync, or token audits become recurring work
```

```yaml
id: 2026-10-04-testing-test-audit-adapted
date: 2026-10-04
discipline: testing-and-qa
status: adapted
source: OpenClaw test-audit skill
source_url: https://github.com/openclaw/openclaw/tree/main/.agents/skills/test-audit
source_ref: 80930af448eb (2026-09-23)
source_path: .agents/skills/test-audit/SKILL.md; .agents/skills/test-audit/CAMPAIGN.md
license: MIT
local_target: test-audit/SKILL.md; test-audit/CAMPAIGN.md
influence_type: paraphrased
summary: Three-mode test value discipline (authoring gate, audit sweep, subsystem campaign) with a shared value bar, junk-pattern checklist, retention bar, candidate-evidence fields, net-negative edit shape, and an eight-step campaign with an R/F/C/D ledger, keeper layer plans, and mutation-checked preservation review.
local_adaptation: OpenClaw commands, sandbox rules, PR tooling, and $-prefixed skill references replaced by local owners (unit-vitest, test-ci-policy, code-review, implement-issue, agent-delegation, TEST_PLAN.md); campaign anecdotes removed; junk patterns regrouped by failure family; description narrowed so ordinary test writing still routes to unit-vitest.
rationale: Local testing skills lacked a procedure for judging whether a test earns its place or for pruning a suite safely; project AGENTS.md files carried ad-hoc retention rules instead.
credit_note: Adapted from the OpenClaw test-audit skill (MIT).
reviewer: Claude (Fable 5.1), decisions by Ronald
next_review: When OpenClaw materially changes .agents/skills/test-audit/, or before the next revision of the local testing skills
```

```yaml
id: 2026-10-04-testing-test-audit-verbatim-rejected
date: 2026-10-04
discipline: testing-and-qa
status: rejected
source: OpenClaw test-audit skill (verbatim install)
source_url: https://github.com/openclaw/openclaw/tree/main/.agents/skills/test-audit
source_ref: 80930af448eb (2026-09-23)
source_path: .agents/skills/test-audit/SKILL.md (validation, landing, description)
license: MIT
local_target: test-audit/SKILL.md
influence_type: negative-example
summary: Do not install the upstream skill as-is; its validation and landing steps call OpenClaw-only scripts and skills, and its description triggers on every test write.
local_adaptation: Content adapted instead (see adapted entry); the OpenClaw tooling, mandatory $autoreview step, and always-on trigger were left out.
rationale: Local projects have none of the referenced tooling, and an always-on trigger would compete with unit-vitest during ordinary implementation.
credit_note: Reviewed and intentionally did not install the OpenClaw runtime skill.
reviewer: Claude (Fable 5.1), decisions by Ronald
next_review: n/a
```

```yaml
id: 2026-10-04-testing-test-audit-tooling-deferred
date: 2026-10-04
discipline: testing-and-qa
status: deferred
source: OpenClaw test-audit skill (campaign mechanics)
source_url: https://github.com/openclaw/openclaw/tree/main/.agents/skills/test-audit
source_ref: 80930af448eb (2026-09-23)
source_path: .agents/skills/test-audit/CAMPAIGN.md (ledger, mutation checks, line-cap baselines)
license: MIT
local_target: test-ci-policy/SKILL.md (possible future owner)
influence_type: comparison-only
summary: Ledger and mutation-check automation, and shrink-only line-cap baselines for test and support code, could make campaigns repeatable.
local_adaptation: Not adopted; the manual procedure landed in test-audit/CAMPAIGN.md.
rationale: No local project has run a campaign yet; tooling should follow a real campaign's needs rather than precede them.
credit_note: Campaign tooling ideas noted from the OpenClaw test-audit skill for possible future adaptation.
reviewer: Claude (Fable 5.1), decisions by Ronald
next_review: After the first local test-pruning campaign
```

```yaml
id: 2026-11-03-matt-pocock-rereview-deferred
date: 2026-11-03
discipline: cross-discipline re-review (skill meta, debugging, testing, planning, docs, architecture)
status: deferred
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: 4ae2317ddb22b046e26455e4f9c9b3aaaf62212d
source_path: skills/productivity/writing-for-agents/SKILL.md; skills/engineering/retro/SKILL.md; skills/engineering/diagnosing-bugs/SKILL.md; skills/engineering/pr/SKILL.md; skills/productivity/grilling/SKILL.md; skills/engineering/domain-modeling/SKILL.md; skills/engineering/tdd/SKILL.md; skills/engineering/codebase-design/SKILL.md; skills/engineering/to-tickets/SKILL.md; SCOPE.md; .out-of-scope/new-skills.md; CHANGELOG.md
license: MIT
local_target: methodology/disciplines/matt-pocock-rereview-2026-11.md; methodology/sources/matt-pocock-skills.md
influence_type: research
summary: Six-month re-review of upstream against all 33 local skills plus the work-specific skills; ranked relevance, overlap map, six local merge candidates, and a classification for trimming instructions that smarter models no longer need.
local_adaptation: None yet. Adoption, merges, and the user-invoked flip wait on Ronald's answers to the open questions in the review; each will get its own log entry and PROVENANCE update when it lands.
rationale: The review is cross-discipline at the user's request, so decisions are deferred rather than taken one discipline at a time inside this pass.
credit_note: Ideas under consideration credit Matt Pocock's writing-for-agents, retro, diagnosing-bugs, pr, grilling, domain-modeling, tdd, codebase-design, and to-tickets skills; the pr skill itself credits Dex Horthy's show-me.
reviewer: Claude (Fable 5.1)
next_review: After the skill-meta slice (writing-for-agents yardstick, skill-review and skill-maintenance merge, user-invoked flip, three-skill trim experiment) lands or is rejected
```

```yaml
id: 2026-11-03-skill-meta-writing-for-agents-yardstick
date: 2026-11-03
discipline: skill meta
status: adapted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: 4ae2317ddb22b046e26455e4f9c9b3aaaf62212d
source_path: skills/productivity/writing-for-agents/SKILL.md; skills/productivity/writing-for-agents/SKILL-MECHANICS.md
license: MIT
local_target: skill-review/SKILL.md; skill-review/references/writing-levers.md; skill-review/PROVENANCE.md
influence_type: paraphrased
summary: The two loads, the model-relative no-op test, the cache rule, the information hierarchy, leading words and the invocation choice become the review order of skill-review and a writing reference reached only when authoring.
local_adaptation: Review checks in the body, fuller levers in a reference; added the five-kind trimming classification from the local re-review; user-invoked skills keep a one-sentence trigger-bearing description because other harnesses ignore the flag; harness-specific tool names added to the safety check.
rationale: The local library had the rules spread over two skills and no stated yardstick; upstream states one that is testable by running the document.
credit_note: Review order and writing levers adapted from Matt Pocock's writing-for-agents skill (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: When upstream writing-for-agents changes behaviour per its CHANGELOG
```

```yaml
id: 2026-11-03-skill-meta-skill-maintenance-superseded
date: 2026-11-03
discipline: skill meta
status: superseded
source: local (skill-maintenance, itself adapted from Peter Steinberger's agent-scripts)
source_url: https://github.com/steipete/agent-scripts
source_ref: 737040cf3a196b1a11aeb1c1c7508ce721545745
source_path: skill-maintenance/SKILL.md; skill-maintenance/scripts/audit-skills.rb; skill-maintenance/agents/openai.yaml; skill-maintenance/PROVENANCE.md
license: MIT
local_target: skill-review/SKILL.md; skill-review/scripts/audit-skills.rb; skill-review/PROVENANCE.md; README.md; methodology/DISCIPLINES.md
influence_type: structural
summary: skill-maintenance merged into skill-review. Both answered "is this skill text earning its context cost", one for a skill and one for a library; the audit script, the three-way finding sort and the "evidence, not verdict" rule carried over.
local_adaptation: Audit example roots updated to the two roots that exist now; Codex interface file dropped because no other local skill carries one; Steinberger attribution moved into skill-review/PROVENANCE.md.
rationale: Two always-loaded descriptions for one bar; decided in the November 2026 re-review (merge candidate 3).
credit_note: Inventory audit approach credits Peter Steinberger's skill-cleaner (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-03-skill-meta-retro-adapted
date: 2026-11-03
discipline: skill meta
status: adapted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: 4ae2317ddb22b046e26455e4f9c9b3aaaf62212d
source_path: skills/engineering/retro/SKILL.md
license: MIT
local_target: retro/SKILL.md; retro/PROVENANCE.md
influence_type: paraphrased
summary: A user-invoked retrospective that reads primary sources, searches eight categories with cues, and proposes at most five environment changes for the person to approve.
local_adaptation: Added a skills category routed through skill-review; replaced CODING_STANDARDS.md with wherever code-review reads rules locally; added the merged-PR source set; carried over the read-only start, fail-closed list, five-action cap and systemic-fix preference from the superseded local skill.
rationale: Decided in the November 2026 re-review (open question 5): propose and let the person decide is the cheap path now that a person is at the keyboard.
credit_note: Categories and posture adapted from Matt Pocock's retro skill (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: When upstream retro changes behaviour per its CHANGELOG
```

```yaml
id: 2026-11-03-skill-meta-run-workflow-retrospective-superseded
date: 2026-11-03
discipline: skill meta
status: superseded
source: local (run-workflow-retrospective)
source_url: none
source_ref: commit 5169d61 (last version before removal)
source_path: run-workflow-retrospective/SKILL.md; run-workflow-retrospective/references/lifecycle-validation.md; run-workflow-retrospective/references/design-sources.md; run-workflow-retrospective/templates/workflow-retrospective.md
license: repository-local
local_target: retro/SKILL.md; retro/PROVENANCE.md; methodology/DISCIPLINES.md
influence_type: negative-example
summary: Deleted. It was a RoundTable scheduler runbook (fingerprints, ledgers, labels, Skill Workshop proposals, named agent path) rather than a retrospective, and RoundTable v1 is decommissioned.
local_adaptation: Five gates carried into retro; everything else removed, nothing moved to another repository.
rationale: Environment fact for one decommissioned system plus choreography; broke the 2026-11-03 decisions on harness-agnostic skills and role-free gates.
credit_note: None.
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-03-skill-meta-user-invoked-flip
date: 2026-11-03
discipline: skill meta
status: adapted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills
source_ref: 4ae2317ddb22b046e26455e4f9c9b3aaaf62212d
source_path: skills/productivity/writing-for-agents/SKILL-MECHANICS.md
license: MIT
local_target: external-skill-adaptation/SKILL.md; openclaw-contribution/SKILL.md; gh-pipeline/SKILL.md; retro/SKILL.md
influence_type: behavioral
summary: Skills that only ever fire when typed get disable-model-invocation true, removing their descriptions from every turn.
local_adaptation: Only skills with no inbound [[links]] from other skills were flipped; start-new-project stays model-invoked because three skills reach it. Descriptions kept as one trigger-bearing sentence for harnesses that ignore the flag.
rationale: Upstream runs 16 of 27 skills user-invoked; this repository ran none. Zero-cost change decided in the November 2026 re-review.
credit_note: Invocation split per Matt Pocock's SKILL-MECHANICS.md (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: After the work-specific skills in ~/.claude/skills get the same pass
```

```yaml
id: 2026-11-03-role-script-removal
date: 2026-11-03
discipline: implementation lifecycle, delegation, review, QA, kickoff (cross-cutting)
status: superseded
source: local (OpenClaw role scripts: Merlin, Vectrix, Claude-review, loop evidence, OpenClaw tool names)
source_url: none
source_ref: commit d22f048 (last version before removal)
source_path: project-manager/SKILL.md; implement-issue/SKILL.md; agent-delegation/SKILL.md; start-new-project/SKILL.md; browser-qa/SKILL.md; code-review/SKILL.md; e2e-playwright/roles/planner.md; e2e-playwright/roles/generator.md; e2e-playwright/roles/healer.md; external-skill-adaptation/templates/discipline-review.md; README.md
license: repository-local
local_target: the same files
influence_type: negative-example
summary: Every runtime line that named an agent (Merlin, Vectrix, Claude-review), a loop-evidence report contract, or an OpenClaw-only tool (autoreview, last30days, x_search, deep-research, the OpenClaw browser profile and memory) was replaced by a gate stated as a required artifact or by harness-neutral wording.
local_adaptation: project-manager gained a Merge Gate (branch with tests and verification, independent review of the PR diff with P0-P3 fixed, PR links the issue). implement-issue and agent-delegation verify the artifact a report points to instead of demanding report fields. code-review describes any automated helper the harness provides. Who implements and who reviews is left to the harness.
rationale: Decision 2 of the November 2026 re-review. The role scripts built trust between agents that could not see each other's work; the harness now shows every participant the same diff, PR and CI, so the report fields were a cache of the environment. Decision 1 (harness-agnostic skills) removes the tool names.
credit_note: None; the artifact-gate framing follows Matt Pocock's cache rule in writing-for-agents (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-05-testing-merge
date: 2026-11-05
discipline: testing
status: superseded
source: local (test-planning, testing-orchestrator, test-ci-policy; authoring gate from test-audit)
source_url: none
source_ref: commit fc51b4b (last version before the merge)
source_path: test-planning/SKILL.md; test-planning/templates/*; testing-orchestrator/SKILL.md; test-ci-policy/SKILL.md; test-audit/SKILL.md (authoring gate and junk patterns)
license: repository-local
local_target: testing/SKILL.md; testing/references/ci-policy.md; testing/references/junk-patterns.md; testing/templates/test-plan.md; testing/templates/coverage-gap.md; testing/PROVENANCE.md; README.md; methodology/DISCIPLINES.md; every runtime [[link]] to the three removed skills
influence_type: structural
summary: Three model-invoked skills and the authoring half of a fourth merged into one testing skill: plan, outside-in loop, authoring gate, auth and test data, enforcement. Script and CI shapes and the audit questions became a reference read only when wiring a project; junk patterns became a reference shared with test-audit.
local_adaptation: Ownership-boundary restatements, example phase prompts, the seed.spec.ts note and the stack-alignment list were dropped as caches and choreography; every gate survived as a list item. Hot words for the activity went from about 3,100 across four skills to about 800 in one.
rationale: Merge candidate 1 and open question 3 of the November 2026 re-review; four always-loaded descriptions for one activity.
credit_note: Sources carried over in testing/PROVENANCE.md: OpenClaw test-audit, Matt Pocock tdd, GStack, SuperPowers, Compound Engineering (all MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-05-test-audit-user-invoked
date: 2026-11-05
discipline: testing
status: adapted
source: Matt Pocock Skills (invocation split) applied to the local test-audit skill
source_url: https://github.com/mattpocock/skills
source_ref: 4ae2317ddb22b046e26455e4f9c9b3aaaf62212d
source_path: skills/productivity/writing-for-agents/SKILL-MECHANICS.md
license: MIT
local_target: test-audit/SKILL.md; test-audit/references/pruning-campaign.md; test-audit/PROVENANCE.md
influence_type: behavioral
summary: test-audit keeps the audit sweep and campaign as a user-invoked skill run on a folder, package or repo; the authoring gate moved to testing.
local_adaptation: CAMPAIGN.md trimmed from 798 to about 510 words and moved under references/; SKILL.md trimmed from 1,181 to about 700 words; junk patterns read from testing/references/junk-patterns.md so there is one source.
rationale: Open question 3 of the November 2026 re-review: the skill has paid off in practice, but it fires only when typed, so its description should cost nothing.
credit_note: Campaign mechanics credit the OpenClaw test-audit skill (MIT), already recorded in test-audit/PROVENANCE.md.
reviewer: Claude (Fable 5.1), with Ronald
next_review: After the first pruning campaign run with the trimmed reference
```

```yaml
id: 2026-11-05-small-merges
date: 2026-11-05
discipline: project lifecycle, delegation, frontend design (cross-cutting)
status: superseded
source: local (add-feature, agent-delegation, design-prompt-export)
source_url: none
source_ref: commit 6fb3405 (last version before the merge)
source_path: add-feature/SKILL.md; agent-delegation/SKILL.md; design-prompt-export/SKILL.md
license: repository-local
local_target: project-manager/SKILL.md; project-manager/references/delegation.md; project-manager/PROVENANCE.md; frontend-design/SKILL.md; frontend-design/PROVENANCE.md; README.md; methodology/DISCIPLINES.md; every runtime [[agent-delegation]] link
influence_type: structural
summary: Three skills whose behaviour composes from existing owners folded in: add-feature as a Feature Intake section of project-manager, agent-delegation as a reference read only when delegating, design-prompt-export as a Prompt Export section of frontend-design.
local_adaptation: Boundary restatements and "when to use" lists dropped as caches; the classification, the packet, the status contract, the controller duties and the TC-EBC frame kept whole. Three always-loaded descriptions removed.
rationale: Merge candidates 2, 5 and 6 of the November 2026 re-review; upstream's closed-catalog rule (no skill when the behaviour composes).
credit_note: Delegation sources (SuperPowers, Compound Engineering, GStack, Matt Pocock, all MIT) recorded in project-manager/PROVENANCE.md.
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-05-skill-review-pass-applied
date: 2026-11-05
discipline: skill meta (cross-cutting trim)
status: adopted
source: local (skill-review library pass over the November 2026 branch)
source_url: none
source_ref: commit 32ff821 (findings) and the three commits that applied them
source_path: methodology/disciplines/skill-review-pass-2026-11.md
license: repository-local
local_target: 17 runtime skills; see the discipline review
influence_type: behavioral
summary: The rewritten skill-review checklist applied to every skill the branch touched: rules stated once, caches of the environment removed, branch-only material gated, no-ops deleted, two deleted phase files, five new gated references.
local_adaptation: Judgment calls recorded under Applied in the discipline review.
rationale: Ronald asked for all thirteen NEEDS WORK verdicts to be fixed before the PR.
credit_note: The checklist itself credits Matt Pocock's writing-for-agents (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: After the second fresh-eyes pass in the same review
```

```yaml
id: 2026-11-05-pstack-review-deferred
date: 2026-11-05
discipline: cross-discipline review (principles, code review, debugging, testing, implementation, state machines, writing, retro)
status: deferred
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/principle-*/SKILL.md; skills/blast-radius/SKILL.md; skills/statechart/SKILL.md; skills/create-formal-verification-skill/SKILL.md; skills/correct/SKILL.md; skills/technical-writing/SKILL.md; skills/unslop/SKILL.md; skills/architect/references/design-red-flags.md; skills/interrogate/SKILL.md; skills/tdd/SKILL.md; skills/poteto-mode/playbooks/opening-a-pr.md; skills/poteto-mode/playbooks/refactoring.md; skills/why/SKILL.md
license: MIT
local_target: methodology/disciplines/pstack-review-2026-11.md; methodology/sources/pstack.md
influence_type: research
summary: Review of 58 pstack skills against the 27 local ones; six Tier 1 ideas (principles as a reference layer, the XState rule-check deliverable, the blast-radius proof ladder, correct's enforcement ladder, a writing standard, the PR briefing shape) and nine Tier 2 lines, all into existing owners; the router, playbooks and multi-model fan-out skipped as harness-bound choreography.
local_adaptation: None yet. Adoption waits on Ronald's answers to the five open questions in the review; each landing slice gets its own log entry and PROVENANCE updates.
rationale: Research only, cross-discipline at the user's request, same method as the November Pocock re-review.
credit_note: Ideas under consideration credit Lauren Tan's pstack (MIT); the principles draw on Ousterhout-style module depth and on the author's own practice.
reviewer: Claude (Fable 5.1), with Ronald
next_review: After the code-review and architecture slice from the pstack review lands or is rejected
```

```yaml
id: 2026-11-08-pstack-principles-reference
date: 2026-11-08
discipline: code review and architecture (principles layer)
status: adapted
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/principle-*/SKILL.md; docs/guide/08-principles.md
license: MIT
local_target: code-review/references/principles.md; code-review/SKILL.md; debugging/SKILL.md; implement-issue/SKILL.md; developing-web-projects/SKILL.md; README.md
influence_type: paraphrased
summary: Twelve engineering principles with their triggers, in one reference reachable from the lifecycle skills and steerable by name.
local_adaptation: Reference file instead of leaf skills (reachability); hosted under code-review instead of the repo root (installed layout is per-skill symlinks); four principles left out because local owners already hold them; each rule paraphrased to under 100 words.
rationale: Open question 1 of the pstack review, decided 2026-11-08. The library had procedures and gates but no stated principles, the kind of instruction that survives model improvement.
credit_note: Principles adapted from Lauren Tan's pstack (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: When pstack's principle set changes materially, or after the first retro that cites a principle by name
```

```yaml
id: 2026-11-08-pstack-red-flags-proof-ladder
date: 2026-11-08
discipline: code review and architecture
status: adapted
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/architect/references/design-red-flags.md; skills/blast-radius/SKILL.md; skills/interrogate/SKILL.md
license: MIT
local_target: code-review/references/architecture.md; code-review/SKILL.md
influence_type: paraphrased
summary: Eight design red flags plus a contract-narrowing flag kept from the Liskov item replace the SOLID checklist; every finding states its certainty on a five-rung proof ladder; a P0 or P1 carries the run that shows it or says unproven.
local_adaptation: The arena and the multi-model adversary panel were not taken; the bar they enforce was. The "one fact it is safe because of" rule became one sentence in Evidence Rules rather than a separate skill.
rationale: Tier 1 items 3 and 8 and Tier 2 item 9 of the pstack review; fills the architecture gap the Pocock review left open.
credit_note: Red flags and proof ladder adapted from Lauren Tan's pstack (MIT); the red flags draw on Ousterhout-style module depth.
reviewer: Claude (Fable 5.1), with Ronald
next_review: None
```

```yaml
id: 2026-11-08-pstack-xstate-rule-check
date: 2026-11-08
discipline: state machines (XState)
status: adapted
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/statechart/SKILL.md; skills/create-formal-verification-skill/SKILL.md
license: MIT
local_target: building-xstate-state-machines/SKILL.md; building-xstate-state-machines/references/rule-check.md; building-xstate-state-machines/PROVENANCE.md
influence_type: structural
summary: A rule check for XState machines: rules as sentences the reader agreed to, predicates over the snapshot, a walk of every reachable state with @xstate/graph, the shortest path to each break, and a Mermaid statechart in the reader's words with breaking states marked.
local_adaptation: XState-native (no TLA+); prototyped first on an internal four-state machine where five rules ran in under a second and three broke, none reached by the existing unit tests. Lessons folded into the recipe: graph 3.x is required for XState 5.3x, invoked actors are stubbed and their outcomes fed as events, context must be projected to what the reader can see.
rationale: Open question 2 of the pstack review, decided 2026-11-08; the highest-value item for state-machine-heavy work.
credit_note: Deliverable shape adapted from Lauren Tan's statechart skill (MIT).
reviewer: Claude (Fable 5.1), with Ronald
next_review: After the check runs on a second, larger machine
```

```yaml
id: 2026-12-08-pocock-pr-storyboard
date: 2026-12-08
discipline: PR demos
status: adapted
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills/pull/1422
source_ref: 7100905
source_path: skills/in-progress/animatic; skills/in-progress/setup-animatic
license: MIT
local_target: setup-pr-demos
influence_type: structural
summary: Repo-local configuration, visual beats and faithful code excerpts, and inspection of the render.
local_adaptation: Use silent stills and real clips, with a written PR section as the starting point.
rationale: Complex changes benefit from showing the decision and the resulting behavior.
credit_note: Storyboard approach adapted from Matt Pocock's animatic draft.
reviewer: Codex
```

```yaml
id: 2026-12-08-pocock-pr-storyboard-voice
date: 2026-12-08
discipline: PR demos
status: rejected
source: Matt Pocock Skills
source_url: https://github.com/mattpocock/skills/pull/1422
source_ref: 7100905
source_path: skills/in-progress/setup-animatic/VOICE.md; skills/in-progress/animatic/kit
license: MIT
local_target: setup-pr-demos
influence_type: comparison-only
summary: Narration, tool selection for speech, and a frame kit.
local_adaptation: Omit those components and use existing repo tooling for optional stills.
rationale: The user requested silent media and a small transparent setup.
credit_note: The adoption covers the storyboard method.
reviewer: Codex
```

```yaml
id: 2026-12-08-max-skills-pr-recording
date: 2026-12-08
discipline: PR demos
status: adapted
source: vasinl124/max-skills
source_url: https://github.com/vasinl124/max-skills
source_ref: 50cfbb10ec88a6faa58c9a270c5e818a65f11b2a
source_path: skills/pr-video/SKILL.md
license: MIT
local_target: setup-pr-demos
influence_type: behavioral
summary: Fixture-matched base and head comparisons, actor-specific capture, repeatable composition.
local_adaptation: Reuse the repo's Playwright fixtures and screencast API, with simple FFmpeg composition.
rationale: Repeatable comparisons and separate actor contexts make a recording meaningful.
credit_note: Capture workflow adapted from the max-skills PR video skill.
reviewer: Codex
```

```yaml
id: 2026-12-08-max-skills-media-branch
date: 2026-12-08
discipline: PR demos
status: rejected
source: vasinl124/max-skills
source_url: https://github.com/vasinl124/max-skills
source_ref: 50cfbb10ec88a6faa58c9a270c5e818a65f11b2a
source_path: skills/pr-video/SKILL.md
license: MIT
local_target: setup-pr-demos
influence_type: comparison-only
summary: Force-pushed Git media branches and GIF previews as default publishing.
local_adaptation: Use native GitHub attachments or repository-accessible workflow artifacts where appropriate.
rationale: Both options support a workflow that leaves binary recordings out of Git history.
credit_note: The adoption covers capture and editing.
reviewer: Codex
```

```yaml
id: 2026-12-08-pstack-pr-state-changes
date: 2026-12-08
discipline: PR demos and state-change review
status: adapted
source: Lauren Tan's pstack and Steve Ruiz's implicit-state prompt
source_url: https://x.com/poteto/status/2119521036660314339
source_ref: 2026-12-08 review of cursor/plugins main
source_path: pstack/skills/statechart/SKILL.md and pstack/skills/create-formal-verification-skill/SKILL.md
license: MIT for pstack
local_target: review-state-changes; setup-pr-demos
influence_type: behavioral
summary: Find implicit state machines, visualize the changed behavior, and verify important rules.
local_adaptation: Use source-derived transition summaries by default. Keep existing executable checks or pstack available for consequential invariants. Add framework-neutral guidance to the target repo during setup.
rationale: Stateful changes cross framework and service boundaries. The lightweight path works for ordinary PRs.
credit_note: Implicit-state discovery from Steve Ruiz and the model-and-chart workflow from Lauren Tan.
reviewer: Codex
```

```yaml
id: 2026-12-08-pstack-blast-radius-skill
date: 2026-12-08
discipline: code review and PR authoring
status: adapted
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/blast-radius/SKILL.md
license: MIT
local_target: blast-radius/SKILL.md; blast-radius/PROVENANCE.md; code-review/SKILL.md; write-pr-description/SKILL.md; README.md
influence_type: paraphrased
summary: A blast-radius skill: find what a change breaks beyond its diff, name the one fact it is safe because of, prove it on a five-rung ladder, and hand back risks, cleared items and the cheapest pre-merge check.
local_adaptation: Paraphrased to about 400 words; dependencies on other pstack skills and the multi-model step removed; model-invoked so code-review and write-pr-description can reach it. Supersedes the partial copies folded into those two skills on 2026-11-08 and 2026-12-08.
rationale: Two callers and a standalone trigger ("what could this break"); one owner beats two partial copies. Revises the November recommendation to fold the idea into code-review only.
credit_note: Adapted from Lauren Tan's blast-radius skill (MIT).
reviewer: Claude (Fable 5.2), with Ronald
next_review: When upstream blast-radius changes materially
```

```yaml
id: 2026-12-09-pstack-correct-and-writing
date: 2026-12-09
discipline: retro; documentation and handoff
status: adapted
source: pstack (cursor/plugins), Lauren Tan
source_url: https://github.com/cursor/plugins/tree/main/pstack
source_ref: 2776ddd2355d6d6c8747d3964600f28daf62f049
source_path: skills/correct/SKILL.md; skills/technical-writing/SKILL.md; skills/unslop/SKILL.md
license: MIT
local_target: retro/SKILL.md; documentation-handoff/references/writing.md; documentation-handoff/SKILL.md; write-pr-description/SKILL.md
influence_type: paraphrased
summary: The enforcement ladder for repeated mistakes enters retro's proposals; a compact writing standard becomes a reference under documentation-handoff that the PR description skill also follows.
local_adaptation: No new skill for either. retro proposes at a named level and says how a check will be shown failing once approved. The writing reference is under 400 words; no-op rules removed after review.
rationale: Tier 1 items 4 and 5 of the pstack review.
credit_note: Adapted from Lauren Tan's correct, technical-writing and unslop skills (MIT).
reviewer: Claude (Fable 5.2), with Ronald
next_review: None
```

```yaml
id: 2026-12-09-audit-frontmatter-check
date: 2026-12-09
discipline: skill meta
status: adopted
source: local (incident of 2026-11-05 and review pass of 2026-12-09)
source_url: none
source_ref: none
source_path: skill-review/scripts/audit-skills.rb
license: repository-local
local_target: skill-review/scripts/audit-skills.rb; skill-review/SKILL.md
influence_type: behavioral
summary: The audit script reports frontmatter problems (missing block, missing name or description, name differing from folder, missing root) and exits non-zero on them. Its line parser, which had only ever read the last frontmatter line, is fixed, so description lengths and overlap are now measured for every skill.
local_adaptation: Block-scalar descriptions are reported but do not fail the run.
rationale: A bulk edit removed a closing frontmatter delimiter in November and the audit did not notice.
credit_note: None.
reviewer: Claude (Fable 5.2), with Ronald
next_review: None
```
