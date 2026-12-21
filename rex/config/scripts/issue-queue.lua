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
-- PR that closes them. When an issue can't be finished (Claude says it can't be built as written,
-- review findings remain, CI keeps failing, the merge is refused) it is labelled `rex:blocked` with
-- a comment saying why, any PR stays open, and the queue moves on. Anything unexpected (an agent
-- exits, a step times out) stops the queue and keeps the worktree for inspection.
--
-- Worktrees: <repo>-wt/issue-<n>, next to the repo. Run notes: <worktree>/.rex-loop/, copied to
-- <repo>/.rex-loop/queue-<run>/issue-<n>/ before the worktree is removed.

local A = rex.args
local SCRIPTS = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/rex/scripts"
local L = dofile(SCRIPTS .. "/lib/agents.lua")("issue-queue")
local review = dofile(SCRIPTS .. "/lib/review.lua")
local sh, must, status, fail = L.sh, L.must, L.status, L.fail

-- ------------------------------------------------------------------ setup --

local HOME = os.getenv("HOME")
local cwd = (A.cwd or os.getenv("PWD")):gsub("^~", HOME)
local ok, common = sh({ "git", "rev-parse", "--path-format=absolute", "--git-common-dir" }, cwd)
if not ok then fail("not a git repository: " .. cwd) end
local repo = common:gsub("/%.git$", "") -- the main checkout, also when started from a worktree
local wt_root = repo .. "-wt"

local info = rex.json.decode(must({ "gh", "repo", "view", "--json", "nameWithOwner,defaultBranchRef" }, repo))
-- PRs go into `develop` when the repo has one, else into the default branch.
local base = A.base
if not base then
  base = sh({ "git", "ls-remote", "--exit-code", "--heads", "origin", "develop" }, repo, 60)
    and "develop" or info.defaultBranchRef.name
end
-- GitHub only closes issues (and records closing references) for PRs into the default branch.
local is_default = base == info.defaultBranchRef.name
local me = must({ "gh", "api", "user", "-q", ".login" }, repo)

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

local function has_label(issue, name)
  for _, l in ipairs(issue.labels or {}) do if l.name == name then return true end end
end

-- Issues with an open PR are already being worked on. Closing references only exist for PRs into the
-- default branch, so also look for a closing keyword in the PR text and for our own branch names.
local function issues_with_open_prs()
  local prs = rex.json.decode(must({ "gh", "pr", "list", "--state", "open", "--limit", "200",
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

local function queue()
  local args = { "gh", "issue", "list", "--state", "open", "--limit", "500", "--json", "number,title,labels,assignees" }
  if A.label then args[#args + 1] = "--label" args[#args + 1] = A.label end
  local issues = rex.json.decode(must(args, repo, 60))
  local taken = issues_with_open_prs()
  local by_number, list = {}, {}
  for _, i in ipairs(issues) do
    local mine = #(i.assignees or {}) == 0
    for _, a in ipairs(i.assignees or {}) do if a.login == me then mine = true end end
    if mine and not taken[i.number] and not attempted[i.number]
      and not has_label(i, "rex:blocked") and not has_label(i, "rex:skip") then
      by_number[i.number] = i
      list[#list + 1] = i
    end
  end
  if only then
    list = {}
    for _, n in ipairs(only) do if by_number[n] then list[#list + 1] = by_number[n] end end
    return list
  end
  local function prio(i)
    for _, l in ipairs(i.labels or {}) do if PRIORITY[l.name] then return PRIORITY[l.name] end end
    return 9
  end
  table.sort(list, function(a, b)
    if prio(a) ~= prio(b) then return prio(a) < prio(b) end
    return a.number < b.number -- oldest first
  end)
  return list
end

if A.dry_run then
  local lines = {}
  for _, i in ipairs(queue()) do lines[#lines + 1] = "#" .. i.number .. " " .. i.title end
  status("done", #lines .. " issues in the queue for " .. info.nameWithOwner .. " (base " .. base .. ")")
  print(table.concat(lines, "\n"))
  return { repo = repo, base = base, queue = lines }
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
  sh({ "gh", kind, "comment", tostring(number), "--body-file", f }, repo, 60)
end

local function label(number, add, remove)
  local args = { "gh", "issue", "edit", tostring(number) }
  if add then args[#args + 1] = "--add-label" args[#args + 1] = add end
  if remove then args[#args + 1] = "--remove-label" args[#args + 1] = remove end
  sh(args, repo, 60)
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
  must({ "git", "commit", "-F", msg_file }, wt)
  must({ "git", "push", "-u", "origin", branch }, wt, 300)
  return true
end

-- Wait for the PR's checks. Returns "pass" (also when the repo has none), or "fail".
local function wait_ci(pr)
  status("working", "PR #" .. pr .. ": waiting for CI")
  local deadline, seen_any, started = os.time() + step_timeout, false, os.time()
  while os.time() < deadline do
    local _, out = sh({ "gh", "pr", "checks", tostring(pr), "--json", "bucket" }, repo, 60)
    local okj, checks = pcall(rex.json.decode, out ~= "" and out or "[]")
    checks = okj and checks or {}
    local pending, failed = false, false
    for _, c in ipairs(checks) do
      seen_any = true
      if c.bucket == "pending" then pending = true end
      if c.bucket == "fail" or c.bucket == "cancel" then failed = true end
    end
    if seen_any and not pending then return failed and "fail" or "pass" end
    -- No checks after two minutes: the repo has no CI for this branch.
    if not seen_any and os.time() - started > 120 then return "pass" end
    rex.sleep(30)
  end
  fail("PR #" .. pr .. ": CI did not finish within " .. step_timeout .. "s")
end

local function work_on(issue)
  local n = issue.number
  local branch = "rex/issue-" .. n .. "-" .. slug(issue.title)
  local wt = wt_root .. "/issue-" .. n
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
    status("working", "#" .. n .. ": resuming in " .. wt)
  else
    -- A clean worktree on a new branch from the latest base (a leftover from a stopped run is replaced).
    must({ "git", "fetch", "origin", base }, repo, 300)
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
    local full = rex.json.decode(must({ "gh", "issue", "view", tostring(n), "--json", "body,comments" }, repo, 60))
    local text = { "# GitHub issue #" .. n .. ": " .. issue.title, "",
      "Implement this issue. Its text comes first, then its comments, oldest first.", "",
      "## Issue text", "",
      (type(full.body) == "string" and full.body ~= "") and full.body or "(no text)" }
    local comments = type(full.comments) == "table" and full.comments or {}
    for i, c in ipairs(comments) do
      if i == 1 then text[#text + 1] = "" text[#text + 1] = "## Comments" end
      local who = type(c.author) == "table" and type(c.author.login) == "string" and c.author.login or "unknown"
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
  local url = must({ "gh", "pr", "create", "--base", base, "--head", branch, "--title", title,
    "--body-file", dir .. "/pr-body.md" }, wt, 120)
  local pr = tonumber(url:match("/pull/(%d+)"))
  status("working", "#" .. n .. ": opened " .. url)

  if verdict ~= "CLEAN" then
    return blocked("Codex still had findings after " .. ran .. " review round(s), so the queue left this PR " ..
      "for you instead of merging it. The last review:\n\n" .. (L.read(dir .. "/review-" .. ran .. ".md") or "(missing)"),
      "pr", pr)
  end

  -- CI: on failure Claude fixes it, Codex reviews just the fix, and the result is pushed.
  local ci = wait_ci(pr)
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
    ci = wait_ci(pr)
  end
  if ci ~= "pass" then
    return blocked("CI still fails after " .. ci_fixes .. " fix attempt(s), so the queue left this PR for you.", "pr", pr)
  end

  -- Merge. The remote branch is deleted separately: `gh pr merge --delete-branch` would also try to
  -- delete the local branch, which the worktree still has checked out.
  local merged, out, err = sh({ "gh", "pr", "merge", tostring(pr), "--" .. merge_method }, repo, 120)
  if not merged then
    return blocked("The queue couldn't merge this PR: " .. (err ~= "" and err or out), "pr", pr)
  end
  sh({ "git", "push", "origin", "--delete", branch }, repo, 120)
  -- `Closes #n` only fires for PRs into the default branch.
  if not is_default then sh({ "gh", "issue", "close", tostring(n), "--comment", "Merged in #" .. pr .. "." }, repo, 60) end
  label(n, nil, "rex:working")
  cleanup(n, wt, branch, { claude, codex })
  status("working", "#" .. n .. ": merged #" .. pr)
  return "merged"
end

-- -------------------------------------------------------------------- run --

local done = { merged = {}, blocked = {} }
while true do
  local list = queue()
  if #list == 0 then
    if not watch then break end
    status("working", "no open issues to work on; checking again in " .. poll .. "s")
    rex.sleep(poll)
  else
    local issue = list[1]
    attempted[issue.number] = true
    local outcome = work_on(issue)
    table.insert(done[outcome], issue.number)
  end
end

local function nums(t)
  local s = {}
  for _, n in ipairs(t) do s[#s + 1] = "#" .. n end
  return #s > 0 and table.concat(s, ", ") or "none"
end
status("done", "queue empty: merged " .. nums(done.merged) .. "; blocked " .. nums(done.blocked))
return { merged = done.merged, blocked = done.blocked, log_dir = log_dir }
