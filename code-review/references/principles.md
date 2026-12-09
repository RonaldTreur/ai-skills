# Principles

Twelve engineering rules, each with the moment it applies. Steer with the names ("use subtract before you add"). Read the one the situation names, not the file.

## Core

**Laziness protocol.** When refactoring, sizing a diff, or tempted to add a layer, an abstraction or a threaded flag: make the smallest change that solves the problem, and put each decision behind one source of truth instead of repeating it.

**Subtract before you add.** When sequencing an addition, refactor or rewrite: remove dead code, redundant validators and stub references first, then build on the simpler base. No speculative guards beyond what the spec demands.

**Minimize reader load.** When reviewing or shaping code that is hard to trace: count the layers between a question and its answer, and the hidden state a reader must hold. Collapse one-caller wrappers and pass-through layers; prefer returns over mutation, locals over fields, fields over module state. The test: can a new reader answer "where does X come from" and "what can change X" in thirty seconds?

**Attack the premise.** When two or more fixes that share one premise have failed the same gate: write the premise down in one sentence and find an observation that would differ if it were false. Make that observation before any third fix. If the evidence contradicts the premise, the cause is elsewhere.

## Architecture

**Model the domain.** When writing stateful logic, or when code branches a lot or repeats a shape assumption across files: encode the domain in a structure. A state machine over scattered booleans, a typed model over loose parameters, a lookup table or discriminated union over branching spread across files, a reducer over ad hoc mutation. The sign you skipped it: a feature that grows an if-chain by one branch, or a second boolean that must stay in sync with the first.

**Type system discipline.** When designing a type or a signature: make illegal states unrepresentable; brand semantic primitives so a `CustomerId` cannot stand in for an `OrderId`; parse external data into the domain type at the boundary (see boundary discipline); exhaust variants so a new one fails the build; derive types from the schema that owns the shape instead of hand-rolling a parallel one.

**Boundary discipline.** When wiring validation, error handling or a framework adapter: validate and handle defensively at the boundary (CLI, config, network, external API), trust typed data inside, and keep business logic in pure functions the shell calls. Two tests: is this data crossing a boundary right now? If not, the check is redundant. Can this be a pure function? Then extract it.

**Make operations idempotent.** When designing a command, a lifecycle step or a processing loop that runs amid crashes, restarts and retries: derive each step from the state that exists, compare it to the goal, apply only the difference. Anything a run leaves behind (a lock, a temp file, a half-written record, a claimed job) must be recognizable as stale by the next run. Ask: what if this runs twice? What if the previous run crashed at every possible point?

## Verification

**Prove it works.** After completing a task, before declaring done: verify against the real artifact (run the feature, read the actual value, inspect the diff), never a proxy, a self-report or "it compiles". When verification fails, suspect the observation method before the system. The strongest proof is a script a reviewer can rerun.

**Fix root causes.** When debugging: reproduce first, then ask why until the answer is a wrong decision in the code, not a consequence of an earlier one. Ask whether the state that triggered the symptom is legitimate. If the system may be in that state, the code that broke on it is the cause. If the state should never exist, a guard where it broke hides the bug; find what produced it. Fix every instance of the same fault, not one.

**Sequence verifiable units.** For multi-step work and for how commits and PRs stack: break the work into units that each end in a state you can check, verify each before starting the next, and order delivery so the sequence proves itself: the failing test first, then the fix; the subtraction before the reshape; the baseline before the treatment.

**Test behavior, not implementation.** When writing, changing or keeping a test, judge it against two imagined edits. Break the behavior (a wrong value, a skipped effect, an effect done twice): the test must fail. Change the internals with every observable result the same: the test must pass. A test that survives the first edit proves nothing; one that fails the second is pinned to the implementation. Derive the expected value from the requirement, never from a run of the code.
