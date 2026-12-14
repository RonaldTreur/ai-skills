---
name: rex-brainstorm-loop
description: Start the Rex brainstorm loop — Claude and Codex panes each work out an approach to an idea (or improvements to an existing plan) in parallel, swap and polish, then debate every difference for up to 5 rounds; Claude presents the result plus where Codex still disagrees. Use when the user says /rex-brainstorm-loop, "run the brainstorm loop", or asks to brainstorm an idea or have a plan improved with Codex in Rex.
---

# Brainstorm loop (Rex)

Starts the `brainstorm_loop` Rex action (defined in `~/.config/rex/init.lua`, script in
`~/.config/rex/scripts/brainstorm-loop.lua`; both are symlinks into `ai-skills/rex/config/`). The action opens a new
"brainstorm" tab: a `brainstorm-loop` log pane at the bottom and fresh `brainstorm-claude` (left) and
`brainstorm-codex` (right) agents above it, so every run starts clean and runs can overlap. You do NOT brainstorm yourself — the panes do. Nobody edits code
or docs; everything is written to the run folder.

Two modes:
- **New idea**: each agent writes an approach (goal, numbered decisions, rejected alternatives, plan, risks).
- **Improve a plan** (`plan` is set): each agent analyzes an existing plan file or folder, including its
  folder structure, and proposes numbered improvements.

The loop:
1. Both agents write an approach (or analyze the plan) at the same time.
2. They read each other's and polish their own with whatever is better.
3. Up to `rounds` (default 5) debate rounds: Claude lists every remaining difference, asks Codex why it
   chose its way and gives its own arguments; Codex concedes (and updates) or holds with reasons. It
   stops early when Claude finds no differences or Codex concedes everything.
4. Claude writes `final.md`: the final approach (or recommended improvements), and separately where
   Codex still disagrees.
5. If Codex agreed in the end, its pane closes; if it still disagrees, it stays open for follow-ups.
6. Claude turns `final.md` into a self-contained `final.html`, which opens in a `terminal-browser` pane
   in Codex's place (or beside it). Skipped with `html=false`, or when `terminal-browser` isn't installed.

## Steps

1. Work out the arguments from the user's message:
   - `idea`: what to brainstorm, in the user's words plus any context they gave. With `plan` it is
     optional focus for the analysis. If neither is clear, ask.
   - `plan`: set it when the user has an existing plan (file or folder) and wants it analyzed and improved.
   - `context`: absolute paths to read — a codebase, a folder of existing docs — newline-separated.
     Paths written in the idea as `/…` or `~/…` are picked up automatically, so this is for paths the
     user referred to some other way (e.g. "this repo": pass `git rev-parse --show-toplevel`).
   - `rounds` (optional, default 5).
   - `html` (optional): `false` skips the HTML page and browser pane at the end.
   - The agents run in the git root of the plan (else of the first context path, else of `cwd`), or in
     that folder outside git; the run folder goes there. Pass `cwd` only when there is no plan or context.
2. Start it (build JSON with jq so quotes in the idea are safe):

   ```sh
   rex do brainstorm_loop --json --args "$(jq -nc --arg idea "$IDEA" --arg cwd "$(pwd)" '{idea:$idea,cwd:$cwd}')"
   ```

   Add `plan`, `context` and `rounds` the same way (`--arg plan "$PLAN"` with `plan:$plan`;
   `--argjson rounds 3` with `rounds:$rounds`). For a plan only: `'{plan:$plan}'`.
3. Wait ~5s, then check that it started: `rex capture -b <block_id from output> --trim | tail -5`.
4. Tell the user it's running and where: the log pane, the agents, and the run folder
   `.rex-loop/brainstorm-<timestamp>/` (the run's `run_dir` in the action's log pane). Don't poll until
   it finishes unless the user asks. If they ask for the result later, read `final.md` in the latest
   run folder (`final.html` is the same text as a page); the debate is in `debate-<round>-claude.md` / `debate-<round>-codex.md`.

If `rex do brainstorm_loop` says the action doesn't exist, run `rex config reload` once and retry.
