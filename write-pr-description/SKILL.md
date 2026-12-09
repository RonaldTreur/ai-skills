---
name: write-pr-description
description: Write or refresh a concise pull request title and description when preparing, opening, or updating a PR after implementation.
---

# Write a PR description

Write a one-minute briefing for a reviewer, in the sentence style of `references/writing.md` under [[documentation-handoff]]. Follow the repo's PR template, title convention, and disclosure requirements. Fit the content below into existing sections. For a small fix, an opener and one evidence bullet may be enough.

## Gather the facts

- Read the issue or request for intent. Compare the PR base and head for the actual behavior and scope. Use decisions from the implementation session when they explain a choice the diff cannot show.
- Read the verification results for the current PR head. Use the actual command, test, or linked run and its result. Say what was not verified when it matters to review. After code or review changes, refresh the description and its evidence.

## Gather visual evidence when it helps review

- **Changed state transitions.** If the change affects branching, event ordering, or a state-dependent rule, apply [[review-state-changes]]. Put its chart or transition summary beside the behavior it explains. Say whether it comes from code or a checked model.
- **Changed visible interactions.** If watching the interaction would help, run the repo's PR demo command against the current head using its seeded scenario. Reuse an inspected recording if it already covers the same head and behavior. Use matched screenshots for a static visual change. `setup-pr-demos` installs or upgrades this workflow when setup is requested. If the repo has no configured demo command, use available screenshots or focused test evidence.
- Include both when the chart explains the paths and the recording shows how one plays out. Give each artifact a sentence telling reviewers what to look for.

## Write the briefing

1. **Title and opener.** Name the outcome for the user or caller. In one or two sentences, say what was wrong or missing, what changes, and why. Link the issue or decision when it provides useful context.
2. **Review focus.** For a non-obvious change, point to the first decision or code path to inspect and ask the question the reviewer can help answer. Include a scope boundary or tradeoff where it affects that decision.
3. **Evidence.** Match actual checks to the behavior they exercise. For consequential changes, map each key promise or acceptance criterion to its check and surface material gaps, open follow-ups and blockers in the visible body. Put logs, long traces, and supporting output behind a link or in one labeled collapsed block.
4. **Merge risk.** Include this when material. Report the [[blast-radius]] result for this head when one exists, and run it when the change touches a contract, stored data, a wire format or a flag: its confirmed risks, the one fact the change is safe because of, and the rung that fact was proven to. Say what a revert would undo. If data writes, external effects, or deployed contracts survive a revert, say how recovery would work or point to the documented plan.

Deliver the title and Markdown body. Preserve existing issue links and reviewer-authored content when refreshing the body.
