# Provenance

Rebuild by keeping the project setup and upgrade steps in the skill, and shipping small Node helpers as optional repo assets. Verify with a real browser clip, a still, and a trimmed silent export. Review both sources below before revisiting scope.

- **Matt Pocock, MIT.** Reviewed [draft PR #1422](https://github.com/mattpocock/skills/pull/1422) at `7100905`, including the setup split, frame guidance, and recorded dry runs. Adapted repo-local configuration, focused visual beats, faithful code excerpts, and visual inspection before delivery. The optional storyboard uses simple stills and captured clips. Voice, speech providers, and the draft rendering kit are out of scope.
- **Vasin, MIT.** Reviewed [max-skills PR video instructions](https://github.com/vasinl124/max-skills/blob/50cfbb10ec88a6faa58c9a270c5e818a65f11b2a/skills/pr-video/SKILL.md) at `50cfbb10ec88a6faa58c9a270c5e818a65f11b2a`. Adapted fixture-matched base and head comparisons, per-actor browser contexts, separated capture and composition, and repeatable PR media refresh. The implementation uses built-in Playwright screencasts, native GitHub attachments, and repo-owned manifests. The external package, media branch, force-push, and GIF publisher are out of scope.

See the [discipline review](../methodology/disciplines/pr-demos.md) and [adaptation log](../methodology/ADAPTATION_LOG.md).

Revision 2 adapts Steve Ruiz's implicit-state discovery prompt and Lauren Tan's [pstack workflow](https://x.com/poteto/status/2119521036660314339) into repo-local PR instructions. See the [companion skill provenance](../review-state-changes/PROVENANCE.md) for reviewed upstream files, attribution, and the optional model-checking route.

## Local Integration Decision (2026-12-08)

Made user-invoked (`disable-model-invocation: true`) because it runs only when setup is requested. The bundled `assets/pr-state-review.md` deliberately restates `review-state-changes` in short form: it is installed into target repos for agents that do not have the skill.
