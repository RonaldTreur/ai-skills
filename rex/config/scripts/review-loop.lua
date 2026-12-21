-- review-loop.lua — Claude implements + self-reviews, Codex reviews against the task,
-- Claude fixes, repeat (max `rounds` Codex reviews). Run from a Rex pane:
--
--   rex do ~/.config/rex/scripts/review-loop.lua task="Add retry to FETCH-HTML"
--   rex do ~/.config/rex/scripts/review-loop.lua task_file=TASK.md rounds=2 base=master
--   rex do ~/.config/rex/scripts/review-loop.lua resume=last skip_impl=true
--
-- Args (all optional except task/task_file):
--   task, task_file   what to implement (inline text, or a path relative to cwd)
--   skip_impl=true    skip the implement step; just review/fix the current diff
--   resume            start Claude by resuming a session: a session id, or `last` (the most recent
--                     one in this repo). It already knows the work, so the task can be short.
--   rounds            max Codex reviews (default 2)
--   base              git ref to diff against (default: merge-base with origin/develop|master|main)
--   cwd               repo dir (default: $PWD of the `rex do` call)
--   claude_cmd        command for a new Claude pane (default "claude")
--   codex_cmd         command for a new Codex pane  (default "codex")
--   step_timeout      seconds to wait per step (default 7200)
--
-- Panes are found by label `loop-claude` / `loop-codex`. Label an existing pane
-- with `rex block label` / set_block_label to reuse it (with `resume`, Claude is always started
-- fresh); otherwise both are started above this script's log pane (the `review_loop` action opens
-- it in a new tab). The agents signal completion by writing sentinel files under
-- <repo>/.rex-loop/<run>/ (git-excluded locally).

local A = rex.args
local SCRIPTS = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/rex/scripts"
local L = dofile(SCRIPTS .. "/lib/agents.lua")("review-loop")

-- ------------------------------------------------------------------ setup --

local cwd = A.cwd or os.getenv("PWD")

local ok, top = L.sh({ "git", "rev-parse", "--show-toplevel" }, cwd)
if not ok then L.fail("not a git repository: " .. tostring(cwd)) end
local repo = top

local task = A.task
if A.task_file then
  task = L.read(A.task_file:sub(1, 1) == "/" and A.task_file or (repo .. "/" .. A.task_file))
  if not task then L.fail("cannot read task_file " .. A.task_file) end
end
if task and task:match("^%s*$") then task = nil end
if not task and not A.skip_impl then L.fail('pass task="..." or task_file=PATH (or skip_impl=true)') end

local base = A.base
if not base then
  for _, ref in ipairs({ "origin/develop", "origin/master", "origin/main", "develop", "master", "main" }) do
    local okm, mb = L.sh({ "git", "merge-base", "HEAD", ref }, repo)
    if okm and mb ~= "" then base = mb break end
  end
  if not base then L.fail("could not determine a base ref; pass base=REF") end
end

local run_id = os.date("%Y%m%d-%H%M%S")
local rel = ".rex-loop/" .. run_id
local dir = repo .. "/" .. rel
local mk = rex.exec({ "mkdir", "-p", dir })
if not mk or not mk.ok then L.fail("cannot create " .. dir) end
L.exclude_run_dirs(repo)

if task then L.write(dir .. "/task.md", task) end

-- ----------------------------------------------------------------- panes --

local claude_cmd = A.claude_cmd or "claude"
if A.resume == "last" then
  claude_cmd = claude_cmd .. " --continue"
elseif A.resume and A.resume ~= "" then
  if not A.resume:match("^[%w%-]+$") then L.fail("resume: not a session id: " .. A.resume) end
  claude_cmd = claude_cmd .. " --resume " .. A.resume
end

-- A resumed session needs a new pane: a running one is a different conversation.
local claude_id = not A.resume and L.find_block("loop-claude") or nil
local codex_id = L.find_block("loop-codex")
local started = {}

local log_id = os.getenv("REX_BLOCK")

if not claude_id and not codex_id then
  local layout = rex.layout.vertical(0.75, -- Claude on top (3/4), Codex below (1/4)
    L.agent_block(claude_cmd, "loop-claude", repo),
    L.agent_block(A.codex_cmd or "codex", "loop-codex", repo))
  local s, err
  if log_id then
    -- Above this script's log pane (the action opens that in a new tab).
    s, err = rex.session.new_split{ anchor_id = log_id, direction = "vertical", side = "before", ratio = 0.8, layout = layout }
  else
    s, err = rex.session.new_window{ window_label = "agents", layout = layout }
  end
  if err then L.fail(err) end
  claude_id, codex_id = s.block_ids[1], s.block_ids[2]
  started[claude_id], started[codex_id] = true, true
else
  local function add(existing, cmd, label, side)
    local s, err = rex.session.new_split{
      -- ratio is the "before" (top) share, which is always Claude here
      anchor_id = existing, direction = "vertical", side = side, ratio = 0.75,
      layout = L.agent_block(cmd, label, repo),
    }
    if err then L.fail(err) end
    started[s.block_ids[1]] = true
    return s.block_ids[1]
  end
  if not claude_id then claude_id = add(codex_id, claude_cmd, "loop-claude", "before") end
  if not codex_id then codex_id = add(claude_id, A.codex_cmd or "codex", "loop-codex", "after") end
end

local claude = L.agent(claude_id, "Claude", started[claude_id])
local codex = L.agent(codex_id, "Codex", started[codex_id])

-- -------------------------------------------------------------------- run --

L.wait_ready(claude)
L.wait_ready(codex)

local rounds = tonumber(A.rounds) or 2
local verdict = dofile(SCRIPTS .. "/lib/review.lua")(L, {
  claude = claude, codex = codex, dir = dir, rel = rel, base = base, rounds = rounds,
  step_timeout = tonumber(A.step_timeout) or 7200,
  skip_impl = A.skip_impl or not task,
  task_hint = A.resume and "You resumed an earlier session: build on what you already know from it." or nil,
})

local summary = verdict == "CLEAN"
  and "review loop finished: Codex is satisfied"
  or ("review loop finished after " .. rounds .. " rounds; last review still had findings (all fix attempts in " .. rel .. ")")
L.status("done", summary)
return { run_dir = dir, base = base, verdict = verdict, claude = claude_id, codex = codex_id }
