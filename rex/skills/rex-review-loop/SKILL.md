---
name: rex-review-loop
description: Start the Rex review loop — a Claude pane implements and self-reviews a task, a Codex pane reviews it adversarially, Claude fixes findings, up to 2 review rounds. Use when the user says /rex-review-loop, "run the review loop", or asks to have something implemented and then reviewed by Codex in Rex.
---

# Review loop (Rex)

Starts the `review_loop` Rex action (defined in `~/.config/rex/init.lua`, script in
`~/.config/rex/scripts/review-loop.lua`; both are symlinks into `ai-skills/rex/config/`). The action opens a small `review-loop` log pane
below this one and reuses or creates the `loop-claude` (top, 3/4) and `loop-codex`
(bottom, 1/4) panes. You do NOT implement or review anything yourself — the panes do.

## Steps

1. Work out the arguments from the user's message:
   - `task`: what to build. If the user gave none and wants only a review of the current
     diff, use `skip_impl: true` instead. If it's unclear, ask.
   - `rounds` (optional, default 2), `base` (optional git ref, default merge-base with master/main).
   - `cwd`: the current repo root (`git rev-parse --show-toplevel`).
2. Start it (build JSON with jq so quotes in the task are safe):

   ```sh
   rex do review_loop --json --args "$(jq -nc --arg task "$TASK" --arg cwd "$(git rev-parse --show-toplevel)" '{task:$task,cwd:$cwd}')"
   ```

   For review-only: `jq -nc --arg cwd "…" '{skip_impl:true,cwd:$cwd}'`. Add `rounds`/`base` the same way.
3. Wait ~5s, then check that it started: `rex capture -b <block_id from output> --trim | tail -5`.
4. Tell the user it's running and where: the log pane, the agents, and the run folder
   `.rex-loop/<timestamp>/` in the repo (reviews and fix notes go there). Don't poll
   until it finishes unless the user asks. If they ask for the result later, read the latest
   `.rex-loop/*/review-*.md` and `fix-*.md` files and the log pane.

If `rex do review_loop` says the action doesn't exist, run `rex config reload` once and retry.
