# PR demo workflow

Reviewed 2026-12-08 by Codex on `feat/setup-pr-demos`. The library's browser QA and Playwright skills own behavioral checks and durable tests. Repo setup for reviewer-facing recordings has a distinct lifecycle and command contract.

| Source | Adapted | Left out |
| --- | --- | --- |
| [Matt Pocock draft #1422](https://github.com/mattpocock/skills/pull/1422), `7100905`. Setup and animatic guidance, frame spec, dry runs. | Repo-local setup, purposeful beats, faithful diff excerpts, test render before use. | Narration, speech configuration, and the rendering kit. |
| [max-skills](../sources/max-skills.md), `50cfbb10ec88a6faa58c9a270c5e818a65f11b2a`. README and PR video skill. | Independent contexts, matched base and head runs, and trimming and composing clips before publication. | Force-pushed media branch, auto-upload, and mandatory paired media on every PR. |

The adopted workflow uses existing repo fixtures, one local rendering command, and optional publication. A silent storyboard is useful for explaining architecture or state transitions. Adopted and omitted decisions are recorded in [the adaptation log](../ADAPTATION_LOG.md) and [skill provenance](../../setup-pr-demos/PROVENANCE.md).

## Verification

The skill validator and review passed. A synthetic consent-retry run captured Chromium video, trimmed it, and combined it with a still into a silent H.264 MP4. Inspection confirmed the final connected state. An invalid trim yielding zero frames failed without leaving a new output file. An independent upgrade exercise preserved the fixture's recording command, Playwright pin, scenario, and ignore rule. Its matching-revision check made no further changes. Live attachment was outside the verification scope.

## State-change reviews

Steve Ruiz's implicit-state discovery prompt and Lauren Tan's [pstack reply](../sources/pstack-pr-state-review.md) broaden the review beyond explicit machines. The companion skill traces the affected lifecycle and puts the changed behavior in the PR. The setup skill adds a portable repo instruction for the same workflow. Formal checking remains available through an existing repo checker or the upstream pstack skills. An inferred chart is labeled as such, and model counterexamples are replayed against the application when possible.

Reviewed sources and decisions are in the [companion provenance](../../review-state-changes/PROVENANCE.md) and [adaptation log](../ADAPTATION_LOG.md).
