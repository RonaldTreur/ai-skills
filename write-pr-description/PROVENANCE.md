# Provenance

Build the PR body from the request, the final diff, and actual verification. Keep the visible body short, and scale review focus, evidence, and risk to the change.

- **Lauren Tan's pstack.** The [Opening a PR playbook](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/playbooks/opening-a-pr.md) informed the brief opener, scoped tradeoffs, blast radius, and actual verification runs.
- **Matt Pocock.** The [PR skill](https://github.com/mattpocock/skills/blob/main/docs/engineering/pr.md) informed small visuals beside claims, before-and-after evidence, and reversibility as a review concern.
- **Apache Flink Agents.** The [AI-assisted PR guide](https://apache.googlesource.com/flink-agents/%2B/19e22488a3e42c761ccfce16c836c5086a4dae64/contribution-guides/ai-assisted-pr.md) informed mapping consequential behavioral claims to checks and keeping gaps visible.
- **Simon Willison.** The [collapsed details write-up](https://simonwillison.net/2026/Nov/9/details-summary/) informed putting supporting detail behind a concise visible briefing.

## Local Integration Decision (2026-12-08)

Now the single owner of the PR body: `implement-issue` and `documentation-handoff` both point here instead of carrying their own lists. It closes the PR briefing item of the pstack review. The merge-risk step gained the author's side of pstack's `blast-radius` skill (MIT): the one fact the change is safe because of, how far it was proven on the ladder defined in `code-review`, and where the author looked beyond the diff.
