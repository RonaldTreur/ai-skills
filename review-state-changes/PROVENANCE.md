# Provenance

Rebuild this skill around a source trace of one changed lifecycle, a reviewer-readable view, and optional verification of a consequential rule. Keep the default usable across frameworks.

- **Steve Ruiz and Lauren Tan.** Reviewed [Lauren's November 8 reply to Steve's implicit-state-machine prompt](https://x.com/poteto/status/2119521036660314339). Adapted agent-led discovery and visualization to the lifecycle affected by a PR.
- **Lauren Tan's pstack, MIT.** Reviewed [statechart](https://github.com/cursor/plugins/blob/main/pstack/skills/statechart/SKILL.md) and [create-formal-verification-skill](https://github.com/cursor/plugins/blob/main/pstack/skills/create-formal-verification-skill/SKILL.md) on 2026-12-08. Adapted reader-oriented charts, explicit invariants, counterexample traces, and replay in the app. A source-derived chart is the default when it answers the review question. Existing repo tooling or pstack can supply stronger evidence when needed. The upstream launchers and installation flow remain upstream.

See the [discipline review](../methodology/disciplines/pr-demos.md) and [adaptation log](../methodology/ADAPTATION_LOG.md).

## Local Integration Decision (2026-12-08)

Connected to the library: `code-review` reaches it for diffs that touch a state machine, and its model-checking reference points at the XState rule check under `building-xstate-state-machines`. The sentence naming pstack's slash commands and linking its files was removed from the model-checking reference (harness-agnostic rule); PR placement of the result is owned by `write-pr-description`.
