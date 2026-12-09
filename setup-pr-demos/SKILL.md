---
name: setup-pr-demos
description: Set up or upgrade a repository's agent-independent PR demo workflow for scripted browser recordings, trimmed MP4s, and optional visual storyboards. Use when asked to add or upgrade PR demo recording in a repo.
disable-model-invocation: true
---

# Set up PR demos

Install or update a repo-owned command that produces a local demo from a repeatable scenario. A developer, shell-capable agent, or CI runner should be able to run it without an agent plugin or model account.

1. **Inspect the repo.** Find its package manager, app start and readiness commands, Playwright configuration, seeded fixtures, authentication, existing media scripts, and PR publishing conventions. In a monorepo, wire the command into the package that owns the browser fixtures. Keep existing working entry points and reuse a compatible recorder or composer.
2. **Set up capture.** Reuse the repo's Playwright package and fixtures. With Playwright 1.59 or newer, prefer a page screencast started after readiness, sign-in, and seed setup. Keep compatible existing capture APIs on older versions unless an upgrade is in scope. Record one real scenario, assert the visible result, and hold it briefly. Use synthetic data and mocked or isolated dependencies for writes, source handoffs, and external notifications. [Capture and composition](references/workflow.md) has the starter files, scenario patterns, and verification.
3. **Wire the command and PR instructions.** Keep app-specific config and scenarios separate from reusable media code. Produce an ignored local H.264 MP4 using the bundled composer if the repo lacks an equivalent. Document how to run the command. Add or merge the [state changes instruction](assets/pr-state-review.md) into the repo's existing PR guidance so any agent can review explicit or implicit transitions and choose when a diagram or recording helps. Use the storyboard recipe in `references/workflow.md` for changes that also need a design explanation.
4. **Update in place.** For an existing installation, follow [Upgrade and publishing](references/upgrades.md). Use the bundled setup revision as the target and preserve working custom scenarios and publishing conventions.
5. **Verify.** Run the public repo command with one representative seeded scenario, verify its assertion and inspect the rendered clip. Repeat the setup or upgrade check against the resulting files to catch duplicate commands, entries, or ignore rules. Report the command, output, revision, and any verification gap. Setup authorizes local verification. Publishing media or changing a PR requires a request that covers that action.

For general browser QA or durable E2E coverage, use the repo's existing workflows. This skill sets up reviewer evidence.
