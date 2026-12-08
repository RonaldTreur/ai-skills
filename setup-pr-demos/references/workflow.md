# Capture and composition

Setup revision **3**. Copy or adapt the media helpers into the target repo, beside the scenarios or in its existing tooling directory. Use the repo's normal runtime and package scripts. Record the setup revision and the paths of installed helpers in the repo's existing developer docs or in `docs/pr-demos.md` if there is no suitable section. The bundled helpers are plain Node ESM for portable invocation. Scenario code can use the repo's TypeScript Playwright runner.

## Capture one real path

- Use the repo's dev-server lifecycle and readiness check. Tie the server to the intended checkout or verified preview revision. An occupied port alone is insufficient evidence of provenance. If needed, start a separate local instance on an explicit port and clean up only processes and worktrees created for the run.
- Prepare an isolated fixture and browser context first. Use a page without another active recording so the demo controls its capture size. Call `recordDemo(page, { path, size }, async () => { ... })` from [record-demo.mjs](../assets/record-demo.mjs) with a `.webm` path. The callback drives the page and asserts the visible outcome using the repo's locators. Enable `actions` selectively where labels help and field contents are safe to show. Allow a short deliberate hold on the final state.
- For a multi-actor flow, use separate authenticated contexts and capture one clip for each step or actor while preserving the order of the real handoff. For before and after, run the base and head at known revisions with equivalent but independently reset synthetic state, viewport and steps. Label both sides and use a still pair for static changes. Show a baseline only when it was actually captured.
- Store raw files and a manifest under an ignored output directory. Record the commit and scenario in the reviewer-facing description. An annotated screenshot or short written summary can accompany the video for reviewers who cannot play it.

## Assemble the review clip

[compose-demo.mjs](../assets/compose-demo.mjs) accepts a JSON manifest and an output path. Each video clip can have a trim start and duration in seconds. Use explicit cut points from the recording or capture only the relevant segments. Still frames have explicit reading durations. Clip paths resolve from the manifest directory.

```json
{
  "width": 1280,
  "height": 720,
  "clips": [
    { "still": "retry-contract.png", "duration": 3 },
    { "video": "retry.webm", "start": 1.4, "duration": 16 }
  ]
}
```

```sh
node scripts/pr-demo/compose-demo.mjs .pr-demo/story.json .pr-demo/demo.mp4
```

Requires FFmpeg with libx264 on PATH, or an executable selected by `FFMPEG_PATH`. The output is silent, with consistent dimensions and frame rate. Use a short clip and check the destination size limit before attaching. Inspect the final export for readable UI, complete steps, and synthetic data, including any code or identifiers visible on cards.

## Use a storyboard when a change needs explanation

Start with a short PR section. Pick a few beats that tell the reviewer what broke, what changed, what the app now does, and where the decision or contract lives. If timing or sequence improves the explanation, render selected diagrams, annotated screenshots, or actual diff excerpts to stills with the repo's tools. Give each still one job and use brief visible labels. Preserve real source paths and line numbers on code excerpts. Combine the stills and real interaction clips in the same manifest. A storyboard can explain the design even when a browser recording would add little.
