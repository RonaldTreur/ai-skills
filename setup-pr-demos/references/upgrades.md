# Upgrade and publishing

## Upgrade

1. Identify the installed setup revision from the repo docs; helper headers carry their own helper revision, which changes only when the helper code does. If nothing is marked, treat the existing implementation as custom. Inventory its inputs, public commands, output paths, auth and seed setup, CI callers and publication destination before editing.
2. Compare the installed workflow with the revision in [Capture and composition](workflow.md). For previously copied helpers, compare against the matching old template from local history when available. Replace unchanged helpers, merge revisions into modified ones, and retain equivalent custom components. Keep public commands and config compatible or migrate affected callers together. Mixed or undocumented revisions need a file-by-file comparison.
3. Preserve existing Playwright versions, lockfiles, assets and publishing choices unless an explicit dependency or workflow change is needed. Update the recorded revision after the supported path is wired and checked. A matching installation needs no file changes. Treat the current installed skill's assets as the upgrade source.

Revision 3 expands the [state changes instruction](../assets/pr-state-review.md) introduced in revision 2 to cover explicit and implicit transitions. Merge it into the target repo's PR guidance or update its existing state-review section in place. The media helpers still carry revision 1.

## Publish

Keep capture and publish as separate commands. When the request authorizes an attachment and the repo uses GitHub, `gh` 2.99.0 or newer can attach an MP4 natively; confirm `gh pr edit --help` lists `--attach` first, and otherwise use the repo's existing destination. Put `![](./path/to/demo.mp4)` in its own paragraph in the PR body file and pass the same file to `gh pr edit <number> --body-file <file> --attach <path>`. For refreshes, fetch the current body, replace the existing demo section in place and preserve other text. For an existing repo convention, use its section markers. Use a local export or an existing approved authenticated artifact destination for restricted media.

If GitHub Actions already handles media, link the read-access workflow artifact or approved private preview in the existing PR comment. The built-in Actions installation token cannot use native attachment uploads. Keep the existing CI trigger and credential model unless the user asks to change them. Capture on untrusted PRs should run with read-only privileges and without publishing credentials.
