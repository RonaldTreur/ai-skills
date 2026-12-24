-- issue-queue.lua — work through a repo's open GitHub issues one at a time. Per issue: a clean
-- worktree on a new branch, fresh Claude/Codex panes, the review loop (Claude implements, Codex
-- reviews, Claude fixes), then commit, push, PR, wait for CI and merge a clean PR. After the merge
-- the worktree and branches are removed and the next issue starts from the updated base. Run from
-- a Rex pane:
--
--   rex do ~/.config/rex/scripts/issue-queue.lua cwd=~/Development/my-app
--   rex do ~/.config/rex/scripts/issue-queue.lua issues=12,15 watch=false
--
-- Args:
--   cwd               the repo (default: $PWD)
--   issues            only these issue numbers, in this order (default: every open issue)
--   label             only issues with this label
--   base              branch to start from and merge into (default: develop if the repo has it,
--                     else the default branch; issues are closed by the queue when it is not the
--                     default branch, since GitHub only closes them for PRs into that)
--   watch             keep polling for new issues when the queue is empty (default true;
--                     with `issues` the default is false)
--   poll              seconds between polls (default 300)
--   rounds            max Codex reviews per issue (default 5)
--   ci_fixes          attempts to fix failing CI before giving up on an issue (default 2)
--   merge_method      squash | merge | rebase (default squash)
--   claude_cmd, codex_cmd, step_timeout   as in the review loop
--   dry_run=true      list the queue in order and stop
--   resume            an issue number whose run stopped while its agents kept working: keep its
--                     worktree and its open queue-claude/queue-codex panes, and continue from the
--                     step that was running
--
-- Skipped: issues labelled `rex:blocked` or `rex:skip`, assigned to someone else, or with an open
-- PR that closes them. Also skipped: an issue written by someone who can't push to the repository.
-- An issue's text and comments become the agents' task, and on a public repository anyone can
-- write them. For the same reason a comment by such a person is left out of the task. When an issue can't be finished (Claude says it can't be built as written,
-- review findings remain, CI keeps failing, the merge is refused) it is labelled `rex:blocked` with
-- a comment saying why, any PR stays open, and the queue moves on.
--
-- The queue keeps going until no issue is left that it can start:
--   * An issue waits while an issue it depends on is open. Its dependencies are every #n under a
--     heading that starts with "Dependencies", "Depends on" or "Blocked by", and every #n after
--     the words "depends on" or "blocked by" on a line elsewhere. It starts once they are closed.
--   * A command that fails because the network or GitHub can't be reached, or because the key
--     agent that signs commits is locked, is tried again until it works (for up to an hour; a
--     commit for up to half a day). Only then does the queue stop.
--   * Anything else unexpected (an agent exits, a step times out) ends that issue only: it is
--     labelled `rex:blocked` with the error, its worktree is kept for inspection, and the queue
--     takes the next issue. Two such failures in a row stop the queue, since the cause is then
--     likely the setup and not the issues.
--
-- Worktrees: <repo>-wt/issue-<n>, next to the repo. Run notes: <worktree>/.rex-loop/, copied to
-- <repo>/.rex-loop/queue-<run>/issue-<n>/ before the worktree is removed.

local A = rex.args
local SCRIPTS = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/rex/scripts"
local L = dofile(SCRIPTS .. "/lib/agents.lua")("issue-queue")
local review = dofile(SCRIPTS .. "/lib/review.lua")
local sh, must, status, fail = L.sh, L.must, L.status, L.fail
local net = L.must_eventually -- must, for commands that need the network: waits out an outage

-- ------------------------------------------------------------------ setup --

local HOME = os.getenv("HOME")
local cwd = (A.cwd or os.getenv("PWD")):gsub("^~", HOME)
local ok, common = sh({ "git", "rev-parse", "--path-format=absolute", "--git-common-dir" }, cwd)
if not ok then fail("not a git repository: " .. cwd) end
local repo = common:gsub("/%.git$", "") -- the main checkout, also when started from a worktree
local wt_root = repo .. "-wt"

local info = rex.json.decode(net({ "gh", "repo", "view", "--json", "nameWithOwner,defaultBranchRef" }, repo, 60))
-- PRs go into `develop` when the repo has one, else into the default branch.
local base = A.base
if not base then
  base = net({ "git", "ls-remote", "--heads", "origin", "develop" }, repo, 60) ~= ""
    and "develop" or info.defaultBranchRef.name
end
-- GitHub only closes issues (and records closing references) for PRs into the default branch.
local is_default = base == info.defaultBranchRef.name
local me = net({ "gh", "api", "user", "-q", ".login" }, repo, 60)

local rounds = tonumber(A.rounds) or 5
local ci_fixes = tonumber(A.ci_fixes) or 2
local poll = tonumber(A.poll) or 300
local step_timeout = tonumber(A.step_timeout) or 7200
local merge_method = A.merge_method or "squash"
local resume = tonumber(A.resume)
if not ({ squash = true, merge = true, rebase = true })[merge_method] then fail("merge_method: squash, merge or rebase") end

local only = nil
if A.issues then
  only = {}
  for n in tostring(A.issues):gmatch("%d+") do only[#only + 1] = tonumber(n) end
end
local watch = A.watch
if watch == nil then watch = only == nil end
if watch == "false" then watch = false end

local run_id = os.date("%Y%m%d-%H%M%S")
local log_dir = repo .. "/.rex-loop/queue-" .. run_id

-- -------------------------------------------------------------- the queue --

local PRIORITY = { P0 = 0, P1 = 1, P2 = 2, P3 = 3 }
local attempted = {}

-- Whose words may become an agent's task: the person who runs the queue, and anyone who can push
-- to the repository. GitHub's answer is "admin" or "write" for them, and "read" or "none" for
-- everyone else; an account it doesn't know (a deleted one, an app) gets an error. `fetch` empties
-- the answers, so a change in who can push is seen at the next look at the queue.
local can_push = {}
local function login_of(author)
  return type(author) == "table" and type(author.login) == "string" and author.login or nil
end
local function trusted(login)
  if not login or login == "" then return false end
  if login == me then return true end
  if can_push[login] == nil then
    local ok, out = L.eventually({ "gh", "api", "repos/" .. info.nameWithOwner .. "/collaborators/" .. login ..
      "/permission", "-q", ".permission" }, repo, 60)
    can_push[login] = ok and (out == "admin" or out == "write")
  end
  return can_push[login]
end
-- Open issues left alone because of who wrote them: number -> login. `told` keeps the log to one
-- line for each.
local outsiders, told = {}, {}

local function has_label(issue, name)
  for _, l in ipairs(issue.labels or {}) do if l.name == name then return true end end
end

-- Issues with an open PR are already being worked on. Closing references only exist for PRs into the
-- default branch, so also look for a closing keyword in the PR text and for our own branch names.
local function issues_with_open_prs()
  local prs = rex.json.decode(net({ "gh", "pr", "list", "--state", "open", "--limit", "200",
    "--json", "number,title,body,headRefName,closingIssuesReferences" }, repo, 60))
  local taken = {}
  for _, pr in ipairs(prs) do
    for _, ref in ipairs(pr.closingIssuesReferences or {}) do taken[ref.number] = true end
    local text = ((pr.title or "") .. "\n" .. (pr.body or "")):lower()
    for n in text:gmatch("%f[%a]close[sd]?%s+#(%d+)") do taken[tonumber(n)] = true end
    for n in text:gmatch("%f[%a]fix[e]?[sd]?%s+#(%d+)") do taken[tonumber(n)] = true end
    for n in text:gmatch("%f[%a]resolve[sd]?%s+#(%d+)") do taken[tonumber(n)] = true end
    local own = (pr.headRefName or ""):match("^rex/issue%-(%d+)")
    if own then taken[tonumber(own)] = true end
  end
  return taken
end

local function nums(t)
  local out = {}
  for _, n in ipairs(t) do out[#out + 1] = "#" .. n end
  return #out > 0 and table.concat(out, ", ") or "none"
end

-- The issues a text names as dependencies: every #n under a heading that starts with
-- "Dependencies", "Depends on" or "Blocked by", and every #n after "depends on" or "blocked by"
-- on a line elsewhere.
local function dependencies(body)
  local deps, seen, under = {}, {}, false
  local function add(n)
    n = tonumber(n)
    if n and not seen[n] then seen[n] = true deps[#deps + 1] = n end
  end
  for line in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
    local heading = line:match("^%s*#+%s+(.-)%s*$")
    if heading then
      local h = heading:lower()
      under = (h:find("^dependenc") or h:find("^depends on") or h:find("^blocked by")) ~= nil
    elseif under then
      for n in line:gmatch("#(%d+)") do add(n) end
    else
      local lower = line:lower()
      local at = lower:find("depends on", 1, true) or lower:find("blocked by", 1, true)
      if at then for n in line:sub(at):gmatch("#(%d+)") do add(n) end end
    end
  end
  return deps
end

local function fetch()
  local issues = rex.json.decode(net({ "gh", "issue", "list", "--state", "open", "--limit", "500",
    "--json", "number,title,labels,assignees,body,author" }, repo, 120))
  can_push, outsiders = {}, {}
  return issues, issues_with_open_prs()
end

-- Splits the open issues into those the queue can start now, in order, and those that wait for
-- another open issue (each with `waits_on`). `finished` holds numbers to treat as closed; the dry
-- run uses it to show the order.
local function pick(issues, taken, finished)
  finished = finished or {}
  local open, by_number, list = {}, {}, {}
  for _, i in ipairs(issues) do
    if not finished[i.number] then
      open[i.number] = true
      local mine = #(i.assignees or {}) == 0
      for _, a in ipairs(i.assignees or {}) do if a.login == me then mine = true end end
      if mine and not taken[i.number] and not attempted[i.number]
        and not has_label(i, "rex:blocked") and not has_label(i, "rex:skip")
        and (not A.label or has_label(i, A.label)) then
        local by = login_of(i.author)
        if trusted(by) then
          by_number[i.number] = i
          list[#list + 1] = i
        else
          outsiders[i.number] = by or "an unknown account"
        end
      end
    end
  end
  if only then
    list = {}
    for _, n in ipairs(only) do if by_number[n] then list[#list + 1] = by_number[n] end end
  else
    local function prio(i)
      for _, l in ipairs(i.labels or {}) do if PRIORITY[l.name] then return PRIORITY[l.name] end end
      return 9
    end
    table.sort(list, function(a, b)
      if prio(a) ~= prio(b) then return prio(a) < prio(b) end
      return a.number < b.number -- oldest first
    end)
  end
  local ready, waiting = {}, {}
  for _, i in ipairs(list) do
    local on = {}
    for _, d in ipairs(dependencies(i.body)) do
      if d ~= i.number and open[d] then on[#on + 1] = d end
    end
    i.waits_on = on
    if #on == 0 then ready[#ready + 1] = i else waiting[#waiting + 1] = i end
  end
  return ready, waiting
end

local function queue() return pick(fetch()) end

local function waiting_text(waiting)
  local out = {}
  for _, i in ipairs(waiting) do out[#out + 1] = "#" .. i.number .. " (for " .. nums(i.waits_on) .. ")" end
  return table.concat(out, ", ")
end

local function outsiders_text()
  local ns, out = {}, {}
  for n in pairs(outsiders) do ns[#ns + 1] = n end
  table.sort(ns)
  for _, n in ipairs(ns) do out[#out + 1] = "#" .. n .. " (" .. outsiders[n] .. ")" end
  return table.concat(out, ", ")
end

if A.dry_run then
  -- The order the queue would work in when every issue gets merged.
  local issues, taken = fetch()
  local finished, lines, waiting = {}, {}, {}
  while true do
    local ready, held = pick(issues, taken, finished)
    waiting = held
    if #ready == 0 then break end
    finished[ready[1].number] = true
    lines[#lines + 1] = "#" .. ready[1].number .. " " .. ready[1].title
  end
  status("done", #lines .. " issues in the queue for " .. info.nameWithOwner .. " (base " .. base .. ")")
  print(table.concat(lines, "\n"))
  if #waiting > 0 then print("Waiting for an issue the queue won't close: " .. waiting_text(waiting)) end
  if next(outsiders) then print("Skipped, written by someone who can't push to the repository: " .. outsiders_text()) end
  return { repo = repo, base = base, queue = lines, waiting = waiting_text(waiting), outsiders = outsiders_text() }
end

must({ "mkdir", "-p", log_dir })
L.exclude_run_dirs(repo)

-- Labels the queue uses; creating one that exists is a no-op with --force.
for name, spec in pairs({
  ["rex:working"] = { "fbca04", "The Rex issue queue is working on this" },
  ["rex:blocked"] = { "d93f0b", "The Rex issue queue couldn't finish this; see the comments" },
}) do
  sh({ "gh", "label", "create", name, "--color", spec[1], "--description", spec[2], "--force" }, repo, 60)
end

-- ------------------------------------------------------------- one issue --

local log_id = os.getenv("REX_BLOCK")

-- The issue in hand, for clearing up after an unexpected failure.
local current = {}

local function start_agents(wt)
  local layout = rex.layout.vertical(0.75, -- Claude on top (3/4), Codex below (1/4)
    L.agent_block(A.claude_cmd or "claude", "queue-claude", wt),
    L.agent_block(A.codex_cmd or "codex", "queue-codex", wt))
  local s, err
  if log_id then
    s, err = rex.session.new_split{ anchor_id = log_id, direction = "vertical", side = "before", ratio = 0.8, layout = layout }
  else
    s, err = rex.session.new_window{ window_label = "issue-queue", layout = layout }
  end
  if err then fail(err) end
  local claude = L.agent(s.block_ids[1], "Claude", true)
  local codex = L.agent(s.block_ids[2], "Codex", true)
  current.agents = { claude, codex }
  L.wait_ready(claude)
  L.wait_ready(codex)
  return claude, codex
end

local function slug(title)
  local s = title:lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
  return s:sub(1, 40):gsub("%-+$", "")
end

local function comment(kind, number, body)
  local f = log_dir .. "/comment.md"
  L.write(f, body)
  L.eventually({ "gh", kind, "comment", tostring(number), "--body-file", f }, repo, 60, 600)
end

local function label(number, add, remove)
  local args = { "gh", "issue", "edit", tostring(number) }
  if add then args[#args + 1] = "--add-label" args[#args + 1] = add end
  if remove then args[#args + 1] = "--remove-label" args[#args + 1] = remove end
  L.eventually(args, repo, 60, 600)
end

-- Remove the worktree and local branch; keep the run notes.
local function cleanup(n, wt, branch, agents)
  for _, b in ipairs(agents or {}) do L.close_block(b.id) end
  sh({ "mkdir", "-p", log_dir .. "/issue-" .. n })
  sh({ "sh", "-c", 'cp -R "$0"/.rex-loop/. "$1"/ 2>/dev/null; true', wt, log_dir .. "/issue-" .. n })
  sh({ "git", "worktree", "remove", "--force", wt }, repo, 60)
  sh({ "git", "branch", "-D", branch }, repo)
  sh({ "rmdir", wt_root }) -- only succeeds once the last worktree is gone
end

-- Commit everything in the worktree with the message Claude wrote, and push.
local function commit_and_push(wt, msg_file, branch)
  must({ "git", "add", "-A" }, wt)
  local nothing = sh({ "git", "diff", "--cached", "--quiet" }, wt)
  if nothing then return false end
  -- A locked key agent can't sign the commit. Someone has to unlock it, so wait up to half a day.
  net({ "git", "commit", "-F", msg_file }, wt, 120, 43200)
  net({ "git", "push", "-u", "origin", branch }, wt, 300)
  return true
end

-- Wait for the PR's checks. Returns "pass" (also when the repo has none), or "fail".
-- For a few seconds after a push GitHub still shows the PR at the commit before it, with that
-- commit's checks. Only checks of the commit in the worktree count.
local has_ci = {}
local function wait_ci(pr, wt)
  status("working", "PR #" .. pr .. ": waiting for CI")
  local head = must({ "git", "rev-parse", "HEAD" }, wt)
  local deadline, seen_any, shown_since = os.time() + step_timeout, false, nil
  while os.time() < deadline do
    local _, shown = sh({ "gh", "pr", "view", tostring(pr), "--json", "headRefOid", "-q", ".headRefOid" }, repo, 60)
    if shown == head then
      shown_since = shown_since or os.time()
      local _, out = sh({ "gh", "pr", "checks", tostring(pr), "--json", "bucket" }, repo, 60)
      local okj, checks = pcall(rex.json.decode, out ~= "" and out or "[]")
      checks = okj and checks or {}
      local pending, failed = false, false
      for _, c in ipairs(checks) do
        seen_any, has_ci[pr] = true, true
        if c.bucket == "pending" then pending = true end
        if c.bucket == "fail" or c.bucket == "cancel" then failed = true end
      end
      if seen_any and not pending then return failed and "fail" or "pass" end
      -- No checks after two minutes, on a PR that never had any: the repo has no CI for this branch.
      if not seen_any and not has_ci[pr] and os.time() - shown_since > 120 then return "pass" end
    end
    rex.sleep(30)
  end
  fail("PR #" .. pr .. ": CI did not finish within " .. step_timeout .. "s")
end

local function work_on(issue)
  local n = issue.number
  local branch = "rex/issue-" .. n .. "-" .. slug(issue.title)
  local wt = wt_root .. "/issue-" .. n
  current = { wt = wt, agents = {} }
  status("working", "#" .. n .. " " .. issue.title)
  label(n, "rex:working")

  local rel = ".rex-loop/issue-" .. n
  local dir = wt .. "/" .. rel
  -- resume=<n>: the run for this issue stopped while its agents kept working. Keep the worktree
  -- and the panes, and continue from the step that was running.
  local resuming = resume == n and L.exists(dir .. "/task.md")
  resume = nil -- only once; a later attempt at the same issue starts clean
  local claude, codex
  if resuming then
    local c, x = L.find_block("queue-claude"), L.find_block("queue-codex")
    if not (c and x) then fail("resume: the queue-claude and queue-codex panes of #" .. n .. " are not open") end
    claude, codex = L.agent(c, "Claude", false), L.agent(x, "Codex", false)
    current.agents = { claude, codex }
    status("working", "#" .. n .. ": resuming in " .. wt)
  else
    -- A clean worktree on a new branch from the latest base (a leftover from a stopped run is replaced).
    net({ "git", "fetch", "origin", base }, repo, 300)
    sh({ "git", "worktree", "remove", "--force", wt }, repo, 60)
    sh({ "git", "branch", "-D", branch }, repo)
    must({ "mkdir", "-p", wt_root })
    must({ "git", "worktree", "add", "-b", branch, wt, "origin/" .. base }, repo, 120)
  end
  local base_sha = must({ "git", "rev-parse", "HEAD" }, wt)
  must({ "mkdir", "-p", dir })
  -- `gh issue view --comments` prints the comments without the issue's own text, so build the
  -- task from JSON: the text first, then each comment.
  if not resuming then
    local full = rex.json.decode(net({ "gh", "issue", "view", tostring(n), "--json", "body,comments" }, repo, 60))
    local text = { "# GitHub issue #" .. n .. ": " .. issue.title, "",
      "Implement this issue. Its text comes first, then its comments, oldest first.", "",
      "## Issue text", "",
      (type(full.body) == "string" and full.body ~= "") and full.body or "(no text)" }
    local comments, left_out = {}, 0
    for _, c in ipairs(type(full.comments) == "table" and full.comments or {}) do
      if trusted(login_of(c.author)) then comments[#comments + 1] = c else left_out = left_out + 1 end
    end
    if left_out > 0 then
      status("working", "#" .. n .. ": left out " .. left_out .. (left_out == 1 and " comment" or " comments") ..
        " by people who can't push to this repository")
    end
    for i, c in ipairs(comments) do
      if i == 1 then text[#text + 1] = "" text[#text + 1] = "## Comments" end
      local who = login_of(c.author)
      text[#text + 1] = ""
      text[#text + 1] = "### Comment by " .. who .. ", " .. (type(c.createdAt) == "string" and c.createdAt or "")
      text[#text + 1] = ""
      text[#text + 1] = type(c.body) == "string" and c.body or ""
    end
    L.write(dir .. "/task.md", table.concat(text, "\n") .. "\n")
    claude, codex = start_agents(wt)
  end
  local function blocked(why, kind, number)
    comment(kind or "issue", number or n, why)
    label(n, "rex:blocked", "rex:working")
    cleanup(n, wt, branch, { claude, codex })
    status("working", "#" .. n .. " blocked: " .. why:match("^[^\n]*"))
    return "blocked"
  end

  local verdict, ran = review(L, {
    claude = claude, codex = codex, dir = dir, rel = rel, base = base_sha, rounds = rounds,
    step_timeout = step_timeout, may_block = true, resume = resuming,
    task_hint = "Work only on this issue; leave anything else you notice for a separate issue.",
  })
  if verdict == "BLOCKED" then
    return blocked("The Rex issue queue didn't build this issue. Claude's explanation:\n\n" ..
      (L.read(dir .. "/impl.md") or "(none)"))
  end

  -- Claude writes the commit message and PR description; the script does the git and GitHub work.
  local function write_messages(step, what)
    L.write(dir .. "/" .. step .. ".md", table.concat({
      "# Commit message" .. (what == "pr" and " and PR description" or ""),
      "",
      "Look at the uncommitted change (`git status`, `git diff`). Do NOT commit or push; the script does.",
      "",
      "Write `" .. rel .. "/commit.txt`: a Conventional Commits message (type(scope): summary, then a body",
      "saying what changed and why), ending with a `Co-Authored-By:` trailer for the Claude model you are,",
      "for example `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.",
      what == "pr" and table.concat({
        "",
        "Write `" .. rel .. "/pr.md`: the PR title on the first line, a blank line, then a short description:",
        "what changed and why, how it was tested, and `Closes #" .. n .. "` on its own line. Mention that Codex",
        "reviewed it (" .. (verdict == "CLEAN" and "clean after " .. ran .. " round(s)" or "findings remain") .. ").",
        "End with the line `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.",
      }, "\n") or "",
      "",
      "As the very last action, create `" .. rel .. "/" .. step .. ".done` containing `DONE`.",
    }, "\n"))
    L.send(claude, "Read " .. rel .. "/" .. step .. ".md and follow its instructions exactly.")
    L.wait_files({ { agent = claude, path = dir .. "/" .. step .. ".done" } }, step_timeout)
  end

  write_messages("message", "pr")
  if not commit_and_push(wt, dir .. "/commit.txt", branch) then
    return blocked("The Rex issue queue worked on this issue but ended without any change to commit.")
  end
  local pr_text = L.read(dir .. "/pr.md") or ("Closes #" .. n)
  local title = pr_text:match("^%s*([^\n]+)") or issue.title
  local pr_body = pr_text:gsub("^%s*[^\n]*\n?", "", 1)
  if not pr_body:find("#" .. n .. "%f[%D]") then pr_body = pr_body .. "\n\nCloses #" .. n .. "\n" end
  L.write(dir .. "/pr-body.md", pr_body)
  local created, url, create_err = L.eventually({ "gh", "pr", "create", "--base", base, "--head", branch,
    "--title", title, "--body-file", dir .. "/pr-body.md" }, wt, 120)
  if not created then
    -- A create that got no answer may still have gone through.
    local found, existing = L.eventually({ "gh", "pr", "view", branch, "--json", "url", "-q", ".url" }, wt, 60, 600)
    if not (found and existing:find("/pull/%d+")) then fail("gh pr create: " .. (create_err ~= "" and create_err or url)) end
    url = existing
  end
  local pr = tonumber(url:match("/pull/(%d+)"))
  status("working", "#" .. n .. ": opened " .. url)

  if verdict ~= "CLEAN" then
    return blocked("Codex still had findings after " .. ran .. " review round(s), so the queue left this PR " ..
      "for you instead of merging it. The last review:\n\n" .. (L.read(dir .. "/review-" .. ran .. ".md") or "(missing)"),
      "pr", pr)
  end

  -- CI: on failure Claude fixes it, Codex reviews just the fix, and the result is pushed.
  local ci = wait_ci(pr, wt)
  for attempt = 1, ci_fixes do
    if ci == "pass" then break end
    local fix_rel = rel .. "/ci-" .. attempt
    must({ "mkdir", "-p", wt .. "/" .. fix_rel })
    local before = must({ "git", "rev-parse", "HEAD" }, wt)
    L.write(wt .. "/" .. fix_rel .. "/task.md", "# Fix the failing CI of PR #" .. pr .. " (issue #" .. n .. ")\n\n" ..
      "Find the failing checks with `gh pr checks " .. pr .. "` and their logs with `gh run view <run-id> --log-failed`.\n" ..
      "Fix the cause in the code or tests (never by skipping or weakening a test), and run the tests locally.\n")
    local v, r = review(L, {
      claude = claude, codex = codex, dir = wt .. "/" .. fix_rel, rel = fix_rel, base = before,
      rounds = rounds, step_timeout = step_timeout, may_block = true,
    })
    if v ~= "CLEAN" then
      return blocked("CI failed on this PR and the queue couldn't fix it (" ..
        (v == "BLOCKED" and "Claude: " .. (L.read(wt .. "/" .. fix_rel .. "/impl.md") or "") or
          "Codex still had findings after " .. r .. " round(s)") .. ").", "pr", pr)
    end
    write_messages("message-ci-" .. attempt, "commit")
    commit_and_push(wt, dir .. "/commit.txt", branch)
    ci = wait_ci(pr, wt)
  end
  if ci ~= "pass" then
    return blocked("CI still fails after " .. ci_fixes .. " fix attempt(s), so the queue left this PR for you.", "pr", pr)
  end

  -- Merge. The remote branch is deleted separately: `gh pr merge --delete-branch` would also try to
  -- delete the local branch, which the worktree still has checked out.
  local merged, out, err = L.eventually({ "gh", "pr", "merge", tostring(pr), "--" .. merge_method }, repo, 120)
  if not merged then
    return blocked("The queue couldn't merge this PR: " .. (err ~= "" and err or out), "pr", pr)
  end
  L.eventually({ "git", "push", "origin", "--delete", branch }, repo, 120, 600)
  -- `Closes #n` only fires for PRs into the default branch.
  if not is_default then
    L.eventually({ "gh", "issue", "close", tostring(n), "--comment", "Merged in #" .. pr .. "." }, repo, 60, 600)
  end
  label(n, nil, "rex:working")
  cleanup(n, wt, branch, { claude, codex })
  status("working", "#" .. n .. ": merged #" .. pr)
  return "merged"
end

-- -------------------------------------------------------------------- run --

-- An issue ended in an error instead of an outcome. Close its panes, keep its worktree, say why on
-- the issue and label it, so the queue can go on with the next one.
local function stopped(issue, err)
  local n = issue.number
  for _, b in ipairs(current.agents or {}) do pcall(L.close_block, b.id) end
  -- The comment is public on a public repo: no home folder in it.
  local shown = tostring(err):gsub(HOME:gsub("%p", "%%%0"), "~")
  pcall(comment, "issue", n, "The Rex issue queue stopped working on this issue because something unexpected happened:\n\n" ..
    "```\n" .. shown .. "\n```\n\n" ..
    "Its worktree `issue-" .. n .. "` is kept for inspection, with the run notes in `.rex-loop/`. " ..
    "Remove the `rex:blocked` label to have the queue start this issue again from a clean worktree.")
  pcall(label, n, "rex:blocked", "rex:working")
  status("working", "#" .. n .. " stopped: " .. (tostring(err):match("^[^\n]*") or ""))
  return "stopped"
end

local done = { merged = {}, blocked = {}, stopped = {} }
local waiting, stopped_in_a_row = {}, 0
while true do
  local ready
  ready, waiting = queue()
  for n, by in pairs(outsiders) do
    if not told[n] then
      told[n] = true
      status("working", "#" .. n .. " skipped: written by " .. by .. ", who can't push to this repository")
    end
  end
  if #ready == 0 then
    if not watch then break end
    status("working", (#waiting > 0 and "waiting: " .. waiting_text(waiting) or "no open issues to work on") ..
      "; checking again in " .. poll .. "s")
    rex.sleep(poll)
  else
    local issue = ready[1]
    attempted[issue.number] = true
    local ok, outcome = pcall(work_on, issue)
    if ok then
      stopped_in_a_row = 0
    else
      -- The network or the key agent stayed away for too long: nothing the next issue can get past.
      if L.gave_up then error(outcome, 0) end
      outcome = stopped(issue, outcome)
      stopped_in_a_row = stopped_in_a_row + 1
    end
    table.insert(done[outcome], issue.number)
    if stopped_in_a_row >= 2 then
      fail("two issues in a row (" .. nums({ done.stopped[#done.stopped - 1], issue.number }) ..
        ") stopped on something unexpected, which points at the setup and not at the issues; the queue stops here")
    end
  end
end

status("done", "queue empty: merged " .. nums(done.merged) .. "; blocked " .. nums(done.blocked) ..
  (#done.stopped > 0 and "; stopped " .. nums(done.stopped) or "") ..
  (#waiting > 0 and "; still waiting: " .. waiting_text(waiting) or ""))
return { merged = done.merged, blocked = done.blocked, stopped = done.stopped, waiting = waiting_text(waiting), log_dir = log_dir }
