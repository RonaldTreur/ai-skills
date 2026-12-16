-- Rex configuration shared across machines. Reload with `rex config reload`.
-- Source: ai-skills/rex/config/init.lua, symlinked to ~/.config/rex/init.lua by rex/install.sh.
--
-- Machine-specific actions and overrides go in ~/.config/rex/local.lua (not in the repo).
-- It runs before the shared actions and may return a table of overrides:
--   return { review_loop_claude = "claude --model …", review_loop_codex = "codex -m …" }
--   (brainstorm_loop_claude / brainstorm_loop_codex work the same way; the issue queue uses the
--   review loop's agents)

local HOME = os.getenv("HOME")
local CONFIG_DIR = HOME .. "/.config/rex"
local TERMINAL = "com.superlogical.terminal"
local REVIEW_LOOP = CONFIG_DIR .. "/scripts/review-loop.lua"
local BRAINSTORM_LOOP = CONFIG_DIR .. "/scripts/brainstorm-loop.lua"
local ISSUE_QUEUE = CONFIG_DIR .. "/scripts/issue-queue.lua"

-- Every Codex command turns off its update check: the update menu would swallow the loop's first
-- instruction (and Enter on it installs the update).
local settings = {
  -- Agents the review loop (and the issue queue) starts (only used when it creates a pane; a reused
  -- `loop-claude` / `loop-codex` pane keeps whatever model it is running).
  review_loop_claude = "claude --model claude-opus-5-5 --effort high",
  review_loop_codex  = "codex -m gpt-6.2-sol -c model_reasoning_effort=high -c check_for_update_on_startup=false",
  -- Agents the brainstorm loop starts. `fable` is Claude Code's alias for the newest Fable model;
  -- Codex has no such alias, so bump the Astra version here when a newer one ships.
  brainstorm_loop_claude = "claude --model fable --effort high",
  brainstorm_loop_codex  = "codex -m gpt-6.2-astra -c model_reasoning_effort=high -c check_for_update_on_startup=false",
}

local LOCAL = CONFIG_DIR .. "/local.lua"
local probe = io.open(LOCAL, "r")
if probe then
  probe:close()
  local overrides = dofile(LOCAL)
  if type(overrides) == "table" then
    for k, v in pairs(overrides) do settings[k] = v end
  end
end

-- Working directory of a terminal block, as a plain path.
local function block_pwd(block_id)
  if not block_id then return nil end
  local r = rex.block.call(TERMINAL, "pwd", { block_id = block_id })
  if not r or not r.pwd then return nil end
  local path = r.pwd:gsub("^file://[^/]*", "")
  return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- Loops run longer than an action may, so each runs as a script in a new tab: its log pane at the
-- bottom (kept open afterwards), the agents above it.
local function run_in_tab(window_label, label, script, params)
  local win, err = rex.session.new_window{
    window_label = window_label,
    layout       = rex.layout.block{
      flavor  = TERMINAL .. ".shell",
      label   = label,
      options = {
        cwd     = params.cwd,
        -- login shell so `rex` is on PATH whatever version is installed
        command = { "/bin/zsh", "-lc", 'exec rex do "$0" --args "$1"', script, rex.json.encode(params) },
        exit    = { on_completion = false },
      },
    },
  }
  if err ~= nil then error(err, 0) end
  return { block_id = win.block_ids[1] }
end

-- The most recent Claude Code sessions started in `dir`, newest first: { id, title, when }.
local function claude_sessions(dir, limit)
  local r = rex.exec({ "/bin/sh", "-c", [[
cd "$HOME/.claude/projects/$0" 2>/dev/null || exit 0
ls -t -- *.jsonl 2>/dev/null | head -n "$1" | while read -r f; do
  t=$(grep -o '"customTitle":"[^"]*"' "$f" | tail -n 1 | cut -d '"' -f 4)
  [ -n "$t" ] || t=$(grep -o '"aiTitle":"[^"]*"' "$f" | tail -n 1 | cut -d '"' -f 4)
  printf '%s\t%s\t%s\n' "${f%.jsonl}" "$(date -r "$f" '+%b %e %H:%M')" "$t"
done]], (dir:gsub("[^%w%-]", "-")), tostring(limit or 15) }, { timeout = 10 })
  local list = {}
  for line in ((r and r.stdout) or ""):gmatch("[^\n]+") do
    local id, when, title = line:match("^([^\t]+)\t([^\t]*)\t?(.*)$")
    if id then list[#list + 1] = { id = id, when = when, title = title ~= "" and title or "(untitled)" } end
  end
  return list
end

-- Claude implements + self-reviews, Codex reviews adversarially, Claude fixes; up to `rounds` reviews.
-- Palette: "Review Loop…" asks for the task (empty: only review the current diff), then which
--          Claude session to use when this folder has earlier ones (new, or one to resume).
-- CLI:     rex do review_loop task="Add retry to FETCH-HTML"
--          rex do review_loop resume=last skip_impl=true
rex.action{
  name        = "review_loop",
  title       = "Review Loop…",
  description = "Claude implements and self-reviews, Codex reviews adversarially, Claude fixes (max 2 rounds).",
  keywords    = "claude codex review implement resume",
  args        = { task = "string?", rounds = "integer?", skip_impl = "boolean?", base = "string?", resume = "string?", cwd = "string?" },
  run         = function(ctx, args)
    local cwd = args.cwd or block_pwd(ctx.block_id)
    if not cwd then error("can't tell which directory to run in; pass cwd=PATH", 0) end
    local task, resume = args.task, args.resume
    if task == nil and not args.skip_impl then
      local answer = rex.ui.input{
        title       = "Review loop: what should Claude build?",
        placeholder = "Describe the task — leave empty to only review the current diff",
        confirm     = "Next",
        timeout     = 900,
      }
      if answer == nil then return end -- cancelled / no answer
      task = answer

      local sessions = claude_sessions(cwd)
      if resume == nil and #sessions > 0 then
        local items = { { id = "new", title = "New Claude session", icon = "plus" } }
        for _, sess in ipairs(sessions) do
          items[#items + 1] = { id = sess.id, title = sess.title, subtitle = sess.when }
        end
        local pick = rex.ui.pick{
          title       = "Review loop: which Claude session?",
          placeholder = "Filter sessions",
          items       = items,
          confirm     = "Start review loop",
          timeout     = 900,
        }
        if pick == nil then return end -- cancelled
        if pick ~= "new" then resume = pick end
      end
    end

    local params = {
      cwd        = cwd,
      rounds     = args.rounds,
      base       = args.base,
      resume     = resume,
      claude_cmd = settings.review_loop_claude,
      codex_cmd  = settings.review_loop_codex,
      skip_impl  = args.skip_impl or (task == nil or task:match("^%s*$") ~= nil) or nil,
    }
    if not params.skip_impl then params.task = task end
    return run_in_tab("review-loop", "review-loop", REVIEW_LOOP, params)
  end,
}

rex.bind("shift+cmd+r", "review_loop")

-- Claude and Codex each work out an approach (or improvements to an existing plan) in parallel,
-- swap and polish, then debate every difference (Claude asks, Codex answers) for up to `rounds`
-- rounds; Claude presents the result. Paths in the idea (/… or ~/…) become context to read.
-- Palette: "Brainstorm Loop…" (asks for the idea, then for an optional plan to improve).
-- CLI:     rex do brainstorm_loop idea="Offline mode for the map in ~/Development/slingshot-v3"
--          rex do brainstorm_loop plan=~/Projects/new-game idea="Focus on the data model"
rex.action{
  name        = "brainstorm_loop",
  title       = "Brainstorm Loop…",
  description = "Claude and Codex each work out an approach (or improve a plan), swap and polish, then debate the differences (max 5 rounds).",
  keywords    = "claude codex brainstorm idea approach plan improve debate",
  args        = { idea = "string?", plan = "string?", context = "string?", rounds = "integer?", html = "boolean?", cwd = "string?" },
  run         = function(ctx, args)
    local idea, plan = args.idea, args.plan
    if (idea == nil or idea:match("^%s*$")) and (plan == nil or plan:match("^%s*$")) then
      idea = rex.ui.input{
        title       = "Brainstorm loop: what's the idea?",
        placeholder = "Describe it; mention a codebase or docs folder by path. Empty if you only want a plan improved",
        confirm     = "Next",
        timeout     = 900,
      }
      if idea == nil then return end -- cancelled
      plan = rex.ui.input{
        title       = "Brainstorm loop: existing plan to improve?",
        placeholder = "Path to a plan file or folder (optional; leave empty for a new idea)",
        confirm     = "Start brainstorm",
        timeout     = 900,
      }
      if plan == nil then return end -- cancelled
      if idea:match("^%s*$") and plan:match("^%s*$") then return end
    end

    local params = {
      idea       = idea ~= "" and idea or nil,
      plan       = plan ~= "" and plan or nil,
      context    = args.context,
      cwd        = args.cwd or block_pwd(ctx.block_id),
      rounds     = args.rounds,
      html       = args.html,
      claude_cmd = settings.brainstorm_loop_claude,
      codex_cmd  = settings.brainstorm_loop_codex,
    }
    -- The focused pane may not report a folder (a browser or agent pane). A full path in the plan
    -- or the idea says where to work anyway: the script runs in that path's folder.
    if not params.cwd then
      local path = params.plan and params.plan:match("^%s*([~/].-)%s*$")
        or (idea or ""):match("[~/][^%s`'\"<>]+")
      if path then
        path = path:gsub("[%.,;:!?%)%]]+$", ""):gsub("^~", os.getenv("HOME")):gsub("/+$", "")
        local r = rex.exec({ "/bin/sh", "-c", 'if [ -d "$0" ]; then cd "$0"; else cd "$(dirname "$0")"; fi && pwd', path }, { timeout = 5 })
        params.cwd = r and r.ok and r.stdout:match("^(.-)%s*$") or nil
      end
    end
    if not params.cwd then
      error("can't tell which folder to work in: give the plan or a folder as a full path (/… or ~/…), or pass cwd=PATH", 0)
    end

    return run_in_tab("brainstorm", "brainstorm-loop", BRAINSTORM_LOOP, params)
  end,
}

rex.bind("shift+cmd+b", "brainstorm_loop")

-- Work through a repo's open GitHub issues: per issue a clean worktree, the review loop, a PR, CI,
-- and a merge when Codex and CI are happy; then clean up and take the next. Keeps polling for new
-- issues until you close its tab.
-- Palette: "Issue Queue…" (asks which issues; empty means every open issue).
-- CLI:     rex do issue_queue issues=12,15
rex.action{
  name        = "issue_queue",
  title       = "Issue Queue…",
  description = "Implement, review and merge a repo's open GitHub issues one by one, each in a fresh worktree.",
  keywords    = "claude codex github issues queue implement review merge worktree",
  args        = { issues = "string?", label = "string?", base = "string?", watch = "boolean?", rounds = "integer?",
                  merge_method = "string?", cwd = "string?" },
  run         = function(ctx, args)
    local cwd = args.cwd or block_pwd(ctx.block_id)
    if not cwd then error("can't tell which directory to run in; pass cwd=PATH", 0) end
    local issues = args.issues
    if issues == nil and args.label == nil then
      issues = rex.ui.input{
        title       = "Issue queue: which issues?",
        placeholder = "Empty: every open issue, oldest first (P0–P3 labels go first). Or numbers: 12, 15",
        confirm     = "Start (merges clean PRs)",
        timeout     = 900,
      }
      if issues == nil then return end -- cancelled
      if issues:match("^%s*$") then issues = nil end
    end
    return run_in_tab("issue-queue", "issue-queue", ISSUE_QUEUE, {
      cwd          = cwd,
      issues       = issues,
      label        = args.label,
      base         = args.base,
      watch        = args.watch,
      rounds       = args.rounds,
      merge_method = args.merge_method,
      claude_cmd   = settings.review_loop_claude,
      codex_cmd    = settings.review_loop_codex,
    })
  end,
}

rex.bind("shift+cmd+i", "issue_queue")
