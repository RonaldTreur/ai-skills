-- review-loop.lua — Claude implements + self-reviews, Codex reviews adversarially,
-- Claude fixes, repeat (max `rounds` Codex reviews). Run from a Rex pane:
--
--   rex do ~/.config/rex/scripts/review-loop.lua task="Add retry to FETCH-HTML"
--   rex do ~/.config/rex/scripts/review-loop.lua task_file=TASK.md rounds=2 base=master
--
-- Args (all optional except task/task_file):
--   task, task_file   what to implement (inline text, or a path relative to cwd)
--   skip_impl=true    skip the implement step; just review/fix the current diff
--   rounds            max Codex reviews (default 2)
--   base              git ref to diff against (default: merge-base with origin/master|master|main)
--   cwd               repo dir (default: $PWD of the `rex do` call)
--   claude_cmd        command for a new Claude pane (default "claude")
--   codex_cmd         command for a new Codex pane  (default "codex")
--   step_timeout      seconds to wait per step (default 7200)
--
-- Panes are found by label `loop-claude` / `loop-codex`. Label an existing pane
-- with `rex block label` / set_block_label to reuse it; otherwise both are
-- started in a new "agents" tab. The agents signal completion by writing
-- sentinel files under <repo>/.rex-loop/<run>/ (git-excluded locally).

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"
local A = rex.args

-- ---------------------------------------------------------------- helpers --

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64(s)
  return ((s:gsub(".", function(c)
    local r, byte = "", c:byte()
    for i = 8, 1, -1 do r = r .. (byte % 2 ^ i - byte % 2 ^ (i - 1) > 0 and "1" or "0") end
    return r
  end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
    if #x < 6 then return "" end
    local c = 0
    for i = 1, 6 do c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0) end
    return B64:sub(c + 1, c + 1)
  end) .. ({ "", "==", "=" })[#s % 3 + 1])
end

-- Report our own state to Rex (Program Status Protocol) and log a line.
local function status(state, msg)
  io.write(string.format("\27]7501;state=%s:app=review-loop:msg=%s\27\\", state, b64(msg)))
  print(os.date("%H:%M:%S") .. "  " .. msg)
  io.flush()
end

local function fail(msg)
  status("error", msg)
  error(msg, 0)
end

local function sh(argv, cwd)
  local r, err = rex.exec(argv, { cwd = cwd, timeout = 30 })
  if r == nil then fail(err) end
  return r.ok, (r.stdout or ""):gsub("%s+$", ""), r.stderr
end

local function exists(path)
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

local function read(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

local function write(path, s)
  local f = assert(io.open(path, "w"))
  f:write(s)
  f:close()
end

-- ------------------------------------------------------------------ setup --

local cwd = A.cwd or os.getenv("PWD")
local rounds = tonumber(A.rounds) or 2
local step_timeout = tonumber(A.step_timeout) or 7200

local ok, top = sh({ "git", "rev-parse", "--show-toplevel" }, cwd)
if not ok then fail("not a git repository: " .. tostring(cwd)) end
local repo = top

local task = A.task
if A.task_file then
  task = read(A.task_file:sub(1, 1) == "/" and A.task_file or (repo .. "/" .. A.task_file))
  if not task then fail("cannot read task_file " .. A.task_file) end
end
if not task and not A.skip_impl then fail('pass task="..." or task_file=PATH (or skip_impl=true)') end

local base = A.base
if not base then
  for _, ref in ipairs({ "origin/master", "origin/main", "master", "main" }) do
    local okm, mb = sh({ "git", "merge-base", "HEAD", ref }, repo)
    if okm and mb ~= "" then base = mb break end
  end
  if not base then fail("could not determine a base ref; pass base=REF") end
end

local run_id = os.date("%Y%m%d-%H%M%S")
local rel = ".rex-loop/" .. run_id
local dir = repo .. "/" .. rel
local mk = rex.exec({ "mkdir", "-p", dir })
if not mk or not mk.ok then fail("cannot create " .. dir) end

-- Keep run artefacts out of git without touching .gitignore.
local _, gitdir = sh({ "git", "rev-parse", "--git-common-dir" }, repo)
if gitdir:sub(1, 1) ~= "/" then gitdir = repo .. "/" .. gitdir end
local excl = gitdir .. "/info/exclude"
if not ("\n" .. (read(excl) or "")):find("\n%.rex%-loop/") then
  local f = io.open(excl, "a")
  if f then f:write("\n.rex-loop/\n") f:close() end
end

if task then write(dir .. "/task.md", task) end

-- ----------------------------------------------------------------- panes --

local function find_block(label)
  local res = rex.session.list_blocks{}
  for _, b in ipairs(res and res.blocks or {}) do
    if b.label == label and b.placement == "placed" then return b.block_id end
  end
end

local function agent_block(cmd, label)
  return rex.layout.block{
    flavor = SHELL,
    label = label,
    options = { command = { "sh", "-c", "exec " .. cmd }, cwd = repo },
  }
end

local claude_id, codex_id = find_block("loop-claude"), find_block("loop-codex")
local started = {}

if not claude_id and not codex_id then
  local w, err = rex.session.new_window{
    window_label = "agents",
    layout = rex.layout.vertical(0.75, -- Claude on top (3/4), Codex below (1/4)
      agent_block(A.claude_cmd or "claude", "loop-claude"),
      agent_block(A.codex_cmd or "codex", "loop-codex")),
  }
  if err then fail(err) end
  claude_id, codex_id = w.block_ids[1], w.block_ids[2]
  started[claude_id], started[codex_id] = true, true
else
  local function add(existing, cmd, label, side)
    local s, err = rex.session.new_split{
      -- ratio is the "before" (top) share, which is always Claude here
      anchor_id = existing, direction = "vertical", side = side, ratio = 0.75,
      layout = agent_block(cmd, label),
    }
    if err then fail(err) end
    started[s.block_ids[1]] = true
    return s.block_ids[1]
  end
  if not claude_id then claude_id = add(codex_id, A.claude_cmd or "claude", "loop-claude", "before") end
  if not codex_id then codex_id = add(claude_id, A.codex_cmd or "codex", "loop-codex", "after") end
end

-- rex.block(...) handles aren't callable in Rex 1.0.1, so call block methods directly.
local claude, codex = { id = claude_id }, { id = codex_id }

local function bcall(b, method, args)
  args = args or {}
  args.block_id = b.id
  return rex.block.call(TERMINAL, method, args)
end

local function screen(b)
  local r = bcall(b, "format", { area = { from = { tag = "active", x = 0, y = 0 } } })
  return r and r.content or ""
end

-- A freshly started TUI is "ready" once its screen has content and stops changing.
local function wait_ready(b, name)
  if not started[b.id] then return end
  status("working", "waiting for " .. name .. " to start")
  rex.sleep(3)
  local prev, stable, deadline = nil, 0, os.time() + 90
  while os.time() < deadline do
    local s = screen(b)
    if #s:gsub("%s", "") > 20 and s == prev then stable = stable + 1 else stable = 0 end
    if stable >= 2 then return end
    prev = s
    rex.sleep(1.5)
  end
  fail(name .. " did not become ready within 90s")
end

local function send(b, text)
  -- Text first, Enter separately: a TUI may treat text+CR in one write as a paste
  -- and not submit it.
  local _, err = bcall(b, "write", { data = text })
  if err then fail(err) end
  rex.sleep(0.5)
  _, err = bcall(b, "write", { data = "\r" })
  if err then fail(err) end
end

-- Wait until `path` exists. Surfaces "blocked" (permission prompts) from the agent.
local function wait_file(path, b, name)
  local deadline, last_blocked = os.time() + step_timeout, false
  while os.time() < deadline do
    if exists(path) then rex.sleep(1) return read(path) end
    local ps = bcall(b, "program_status")
    local blocked = false
    for _, rec in ipairs(ps and ps.records or {}) do
      if rec.state == "blocked" then blocked = true end
    end
    if blocked and not last_blocked then status("blocked", name .. " is waiting for you") end
    if not blocked and last_blocked then status("working", name .. " resumed") end
    last_blocked = blocked
    rex.sleep(3)
  end
  fail("timed out waiting for " .. name .. " (" .. path .. ")")
end

-- --------------------------------------------------------------- prompts --

local DIFF = string.format(
  "the change set is everything that differs from base commit %s: run `git diff %s` (working tree vs base, " ..
  "committed + uncommitted) and `git status --porcelain` for untracked files.", base, base)

local function step_file(name, body)
  write(dir .. "/" .. name, body)
  return rel .. "/" .. name
end

local function ask(b, name, file)
  send(b, "Read " .. file .. " and follow its instructions exactly.")
  status("working", name .. ": " .. file)
end

-- -------------------------------------------------------------------- run --

wait_ready(claude, "Claude")
wait_ready(codex, "Codex")

if not A.skip_impl then
  ask(claude, "Claude implementing", step_file("01-implement.md", table.concat({
    "# Implement",
    "",
    "Implement the task in `" .. rel .. "/task.md` in this repository.",
    "",
    "1. Implement it fully, following the repo's conventions; add/update tests and run them.",
    "2. Then self-review your own change critically: " .. DIFF,
    "   Fix everything you find (correctness, edge cases, security, tests, naming, dead code).",
    "3. Do NOT commit or push. Leave the changes in the working tree.",
    "4. Write a short summary of what you built and what your self-review changed to `" .. rel .. "/impl.md`.",
    "5. As the very last action, create the file `" .. rel .. "/impl.done` containing `DONE`.",
  }, "\n")))
  wait_file(dir .. "/impl.done", claude, "Claude")
end

local verdict
for r = 1, rounds do
  local prev = ""
  if r > 1 then
    prev = table.concat({
      "",
      "This is review round " .. r .. ". Your previous review is `" .. rel .. "/review-" .. (r - 1) .. ".md` and the",
      "author's response is `" .. rel .. "/fix-" .. (r - 1) .. ".md`. Verify each earlier finding is genuinely fixed;",
      "if the author disputed one, judge whether the rebuttal holds. Then look for anything new, including",
      "regressions introduced by the fixes.",
    }, "\n")
  end
  ask(codex, "Codex review " .. r, step_file("02-review-" .. r .. ".md", table.concat({
    "# Adversarial review (round " .. r .. ")",
    "",
    "You are an adversarial senior reviewer. Another agent implemented the task in `" .. rel .. "/task.md`" ..
      (A.skip_impl and "" or " (its notes: `" .. rel .. "/impl.md`)") .. ".",
    "Review the change: " .. DIFF,
    "Try hard to break it: wrong behaviour vs the task, edge cases, error handling, races, security and",
    "data-handling issues, missing/weak tests, API/contract breaks. Read surrounding code as needed and run",
    "the tests if useful. Do NOT modify any source files.",
    prev,
    "",
    "Write your findings to `" .. rel .. "/review-" .. r .. ".md`: one section per finding with severity",
    "(blocker/major/minor), file:line, what is wrong, a concrete failing scenario, and a suggested fix.",
    "Skip pure style nits unless they hide a bug.",
    "",
    "As the very last action, create `" .. rel .. "/review-" .. r .. ".done` whose first line is exactly",
    "`CLEAN` (no blocker/major/minor findings) or `ISSUES`.",
  }, "\n")))
  local done = wait_file(dir .. "/review-" .. r .. ".done", codex, "Codex")
  verdict = (done:match("^%s*(%u+)") or "ISSUES")
  if verdict == "CLEAN" then
    status("done", "Codex review " .. r .. ": clean")
    break
  end

  ask(claude, "Claude fixing round " .. r, step_file("03-fix-" .. r .. ".md", table.concat({
    "# Fix review findings (round " .. r .. ")",
    "",
    "Codex reviewed your change; findings are in `" .. rel .. "/review-" .. r .. ".md`.",
    "For each finding: verify it against the code. Fix every valid one (add a test where it makes sense).",
    "If one is wrong, do not change code for it — explain why with evidence.",
    "Re-run the tests. Do NOT commit or push.",
    "",
    "Write `" .. rel .. "/fix-" .. r .. ".md` listing each finding as FIXED (what changed) or DISPUTED (why).",
    "As the very last action, create `" .. rel .. "/fix-" .. r .. ".done` containing `DONE`.",
  }, "\n")))
  wait_file(dir .. "/fix-" .. r .. ".done", claude, "Claude")
end

local summary = verdict == "CLEAN"
  and "review loop finished: Codex is satisfied"
  or ("review loop finished after " .. rounds .. " rounds; last review still had findings (all fix attempts in " .. rel .. ")")
status("done", summary)
return { run_dir = dir, base = base, verdict = verdict, claude = claude_id, codex = codex_id }
