# Rex

Shared Rex setup: config, the Lua scripts its actions run, and the skills that drive Rex from Claude Code and Codex. Keeping them here lets every machine use the same setup.

## Layout

```text
rex/
  config/init.lua      shared actions and key bindings  -> ~/.config/rex/init.lua
  config/scripts/      Lua scripts the actions run      -> ~/.config/rex/scripts
  config/scripts/lib/  code the scripts share (agent panes, the review steps)
  skills/<name>/       skills that drive Rex            -> ~/.claude/skills/<name>, ~/.agents/skills/<name>, ~/.codex/skills/<name>
  install.sh           creates the symlinks above
```

Not in the repo:

- `~/.config/rex/local.lua`: actions and settings for one machine only (see below).
- The `rex` skill itself, which `rex skill setup` installs and keeps up to date.

## Install on a machine

1. Install Rex, then let it set up its own skill and hooks for the agents:

   ```sh
   rex skill setup
   ```

2. Clone this repo (any path works; the installer links to wherever it lives) and run the installer:

   ```sh
   git clone https://github.com/RonaldTreur/ai-skills.git ~/Development/skills
   ~/Development/skills/rex/install.sh
   ```

   It links `init.lua`, `scripts/` and every skill in `skills/`. If something is already at one of those paths, it is moved to `<name>.bak.<timestamp>` first. Skill folders are only linked for agents whose skills folder exists (`~/.claude/skills`, `~/.agents/skills`, `~/.codex/skills`), and never into a skills folder that is itself a link to this repo. Running it again is safe: links that are already right are left alone.

3. Optionally create `~/.config/rex/local.lua` for this machine (see below).

4. Check the config and load it:

   ```sh
   rex config check
   rex config reload
   rex actions | grep review_loop
   ```

The symlinks point into the working copy, so whatever branch is checked out is what Rex runs. Don't check out a branch without `rex/` while Rex is using it.

## Machine-specific config: `local.lua`

The shared `init.lua` runs `~/.config/rex/local.lua` first, if it exists. Use it for anything that only works on one machine, such as actions for locally installed apps. It can also return a table that overrides shared settings:

```lua
-- ~/.config/rex/local.lua
rex.action{
  name  = "my_local_action",
  title = "Something only this machine has",
  run   = function(ctx, args) --[[ ... ]] end,
}

return {
  review_loop_claude = "claude --model claude-opus-5-5 --effort high",
  review_loop_codex  = "codex -m gpt-6.2-sol -c model_reasoning_effort=high",
}
```

Settings you can override:

| Key | Used for |
| --- | --- |
| `review_loop_claude` | Command for a new `loop-claude` pane in the review loop, and for Claude in the issue queue |
| `review_loop_codex` | Command for a new `loop-codex` pane in the review loop, and for Codex in the issue queue |
| `brainstorm_loop_claude` | Command for a new `brainstorm-claude` pane in the brainstorm loop |
| `brainstorm_loop_codex` | Command for a new `brainstorm-codex` pane in the brainstorm loop |

Keep `-c check_for_update_on_startup=false` in any Codex command you override: otherwise Codex can open with an update menu that swallows the loop's first instruction.

## Adding things

- **A skill:** create `skills/<name>/SKILL.md`, run `install.sh`, and list it below.
- **An action:** add it to `config/init.lua` if every machine should have it, otherwise to `local.lua`. Then run `rex config check && rex config reload`.
- **A script:** put it in `config/scripts/` and refer to it as `~/.config/rex/scripts/<file>.lua`, so the path works on every machine.

## Skills

- [rex-review-loop](skills/rex-review-loop/SKILL.md): Claude implements and self-reviews, Codex reviews adversarially, Claude fixes; Claude can resume an earlier session (the `review_loop` action, `shift+cmd+r`).
- [rex-issue-queue](skills/rex-issue-queue/SKILL.md): works through a repo's open GitHub issues one by one, each in a fresh worktree: the review loop, a PR, CI, and a merge when both are clean; then cleanup and the next issue (the `issue_queue` action, `shift+cmd+i`).
- [rex-brainstorm-loop](skills/rex-brainstorm-loop/SKILL.md): Claude and Codex each work out an approach to an idea (or improvements to an existing plan, with `plan=`) in parallel, swap and polish, then debate every difference for up to 5 rounds; Claude presents the result and where Codex still disagrees, as a page in a terminal-browser pane. Paths in the idea become context to read (the `brainstorm_loop` action, `shift+cmd+b`).
