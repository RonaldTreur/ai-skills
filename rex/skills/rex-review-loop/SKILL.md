---
name: rex-review-loop
description: Start the Rex review loop — a Claude pane implements and self-reviews a task, a Codex pane reviews it against the task, Claude fixes findings, up to 2 review rounds. Use when the user says /rex-review-loop, "run the review loop", or asks to have something implemented and then reviewed by Codex in Rex.
---

# Review loop (Rex)

Starts the `review_loop` Rex action (defined in `~/.config/rex/init.lua`, script in
`~/.config/rex/scripts/review-loop.lua`; both are symlinks into `ai-skills/rex/config/`). The action opens a new "review-loop" tab with
a `review-loop` log pane at the bottom, and reuses the `loop-claude` / `loop-codex` panes if they
exist anywhere, otherwise creates them above the log pane: `loop-claude` (top, 3/4) and `loop-codex`
(bottom, 1/4) panes. You do NOT implement or review anything yourself — the panes do.

With `resume`, the Claude pane resumes an earlier Claude Code session (`claude --resume <id>`, or
`--continue` for `last`) instead of starting fresh, so it already knows the work. Without a `task`
it then only reviews the current diff, and Claude fixes the findings with that context.

If an agent asks a question at startup (trusting a new folder), the loop waits and the log says so:
the user answers it in the agent's pane.

## Steps

1. Work out the arguments from the user's message:
   - `task`: what to build. If the user gave none and wants only a review of the current
     diff, use `skip_impl: true` instead. If it's unclear, ask.
   - `resume` (optional): a Claude session id, or `last` for the most recent session in the repo.
     Use it when the user wants the loop to continue an existing Claude conversation.
   - `rounds` (optional, default 2), `base` (optional git ref, default merge-base with develop, else master/main).
   - `cwd`: the current repo root (`git rev-parse --show-toplevel`).
2. Start it (build JSON with jq so quotes in the task are safe):

   ```sh
   rex do review_loop --json --args "$(jq -nc --arg task "$TASK" --arg cwd "$(git rev-parse --show-toplevel)" '{task:$task,cwd:$cwd}')"
   ```

   For review-only: `jq -nc --arg cwd "…" '{skip_impl:true,cwd:$cwd}'`. Add `rounds`/`base`/`resume` the same way.
   From the palette (`shift+cmd+r`), the action asks for the task and then offers the folder's recent
   Claude sessions to resume.
3. Wait ~5s, then check that it started: `rex capture -b <block_id from output> --trim | tail -5`.
4. Tell the user it's running and where: the log pane, the agents, and the run folder
   `.rex-loop/<timestamp>/` in the repo (reviews and fix notes go there). Don't poll
   until it finishes unless the user asks. If they ask for the result later, read the latest
   `.rex-loop/*/review-*.md` and `fix-*.md` files and the log pane.

If `rex do review_loop` says the action doesn't exist, run `rex config reload` once and retry.
