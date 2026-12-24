---
name: rex-issue-queue
description: Start the Rex issue queue — it works through a repo's open GitHub issues one by one, each in a fresh worktree: Claude implements, Codex reviews, Claude fixes, then it opens a PR, waits for CI and merges clean PRs before cleaning up and taking the next issue. Use when the user says /rex-issue-queue, "run the issue queue", or asks to have a repo's GitHub issues (or a list of them) implemented, reviewed and merged in Rex.
---

# Issue queue (Rex)

Starts the `issue_queue` Rex action (defined in `~/.config/rex/init.lua`, script in
`~/.config/rex/scripts/issue-queue.lua`; both are symlinks into `ai-skills/rex/config/`). It opens a
new "issue-queue" tab with an `issue-queue` log pane at the bottom, and for each issue starts fresh
`queue-claude` / `queue-codex` panes above it. You do NOT implement, review or merge anything
yourself — the queue does.

Per issue, oldest first (issues labelled `P0`–`P3` go first):
1. A new branch `rex/issue-<n>-<slug>` from the latest base (`develop` if the repo has one), in a
   clean worktree at `<repo>-wt/issue-<n>`, labelled `rex:working`.
2. The review loop in that worktree: Claude implements and self-reviews, Codex reviews, Claude fixes
   (up to 5 rounds). Claude may refuse an issue that can't be built as written.
3. Claude writes the commit message and PR description; the queue commits, pushes and opens the PR
   (`Closes #<n>`). GitHub only closes issues for PRs into the default branch, so for `develop` the
   queue closes the issue itself after the merge.
4. Clean review: it waits for CI. A failing check goes back to Claude (fix → Codex review → push, up
   to 2 times). Green: the PR is merged (squash by default) and the remote branch deleted.
5. The worktree and local branch are removed; run notes are kept in `<repo>/.rex-loop/queue-<run>/`.

When an issue can't be finished (refused, review findings left, CI keeps failing, merge refused) it
is labelled `rex:blocked` with a comment saying why, the PR (if any) stays open, and the queue moves
on. Skipped: issues labelled `rex:blocked` or `rex:skip`, assigned to someone else, or with an open
PR for them (a closing keyword such as `Closes #<n>` in its text, or the queue's own branch name).
Also skipped: an issue written by someone who can't push to the repository, and such a person's
comments are left out of the task. Issue text becomes the agents' task, and on a public repository
anyone can write it. The log pane names what was skipped or left out.
With no issues left it checks for new ones every 5 minutes until the tab is closed.

The queue keeps going until no issue is left that it can start:

- **Dependencies:** an issue waits while an issue it depends on is open, and starts once that one is
  closed. Its dependencies are every `#<n>` under a heading that starts with "Dependencies",
  "Depends on" or "Blocked by", and every `#<n>` after "depends on" or "blocked by" on a line
  elsewhere. An issue that waits for a blocked or skipped issue is reported as still waiting when
  the queue ends. The dry run lists these.
- **Outages:** a command that fails because the network or GitHub can't be reached, or because the
  key agent that signs commits is locked, is tried again until it works: for up to an hour, and a
  commit for up to half a day. The log pane says what it waits for. Only after that does the queue stop.
- **Quiet agents:** an agent that stops before it has written its result is reminded after ten
  quiet minutes, twice at most. The log pane says so. After that the step times out.
- **Other failures:** an agent that exits or a step that times out ends that issue only. It gets
  `rex:blocked` and a comment with the error, its panes are closed, its worktree is kept, and the
  queue takes the next issue. Two of these in a row stop the queue, because the cause is then likely
  the setup.

The queue merges on its own: starting it is the user's go-ahead for merging every PR that passes
Codex's review and CI. Make sure that's what the user wants before starting it.

## Steps

1. Work out the arguments from the user's message:
   - `cwd`: the repo (`git rev-parse --show-toplevel`).
   - `issues` (optional): specific issue numbers, in order, e.g. `"12,15"`. Default: every open issue.
     With `issues`, the queue stops when they're done instead of polling.
   - `label` (optional): only issues with this label.
   - `base` (optional): the branch to work from and merge into. Default: `develop` when the repo has
     one, else the default branch. Only pass it for something else.
   - `rounds`, `merge_method` (`squash`/`merge`/`rebase`), `watch` (false: stop when the queue is empty).
2. Show the user what it would pick up, before anything runs:

   ```sh
   rex do ~/.config/rex/scripts/issue-queue.lua --args "$(jq -nc --arg cwd "$REPO" '{cwd:$cwd,dry_run:true}')"
   ```

3. Start it (build JSON with jq; add the other arguments the same way):

   ```sh
   rex do issue_queue --json --args "$(jq -nc --arg cwd "$REPO" '{cwd:$cwd}')"
   ```

4. Wait ~10s, then check that it started: `rex capture -b <block_id from output> --trim | tail -5`.
5. Tell the user it's running, in which tab, and that it merges clean PRs. Don't poll until it
   finishes unless the user asks. For progress later: the log pane, `gh pr list`, and the
   `rex:working` / `rex:blocked` labels.

The repo must be trusted by Claude Code and Codex (worktrees inherit that); otherwise each new
worktree's agents ask, and the queue waits for the user to answer in their panes.

If `rex do issue_queue` says the action doesn't exist, run `rex config reload` once and retry.
