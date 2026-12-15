-- brainstorm-loop.lua — Claude and Codex each work out an approach to an idea (or improvements
-- to an existing plan) in parallel, swap and polish, then debate every remaining difference
-- (Claude asks, Codex answers) for up to `rounds` rounds. Claude ends with its final result and
-- the points Codex still disagrees with. Run from a Rex pane:
--
--   rex do ~/.config/rex/scripts/brainstorm-loop.lua idea="Offline mode for the map in ~/Development/slingshot-v3"
--   rex do ~/.config/rex/scripts/brainstorm-loop.lua plan=~/Projects/new-game rounds=3
--
-- Args (idea/idea_file, or plan, is required):
--   idea, idea_file   what to brainstorm (inline text, or a path relative to cwd). Paths in the
--                     text that exist on disk (/… or ~/…) are added to `context` automatically.
--   plan              an existing plan (file or folder, with its folder structure) to analyze and
--                     improve instead of starting from scratch; `idea` then adds focus (optional)
--   context           extra paths to read: codebases, doc folders (array, or newline-separated)
--   rounds            max debate rounds (default 5); ends early once they agree
--   cwd               fallback working dir when no plan/context is given (default: $PWD)
--   claude_cmd        command for a new Claude pane (default "claude")
--   codex_cmd         command for a new Codex pane  (default "codex")
--   step_timeout      seconds to wait per step (default 3600)
--   html=false        skip the last step: Claude writes final.html and it opens in a
--                     terminal-browser pane (skipped anyway when terminal-browser isn't installed)
--   dry_run=true      write the brief and stop before touching any pane (shows what resolved)
--
-- Each run starts fresh `brainstorm-claude` / `brainstorm-codex` panes above this script's log
-- pane (the `brainstorm_loop` action opens it in a new tab). Nothing outside the run folder is changed. The agents
-- signal completion by writing sentinel files under <root>/.rex-loop/brainstorm-<run>/. <root>
-- is the git root (git-excluded locally) or folder of the plan, else of the first context path,
-- else of cwd: the agents run there, so they can write the run folder without permission prompts.

local A = rex.args
local SCRIPTS = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/rex/scripts"
local L = dofile(SCRIPTS .. "/lib/agents.lua")("brainstorm-loop")
local status, fail, sh, exists, read, write = L.status, L.fail, L.sh, L.exists, L.read, L.write

-- ------------------------------------------------------------------ setup --

local cwd = A.cwd or os.getenv("PWD")
local rounds = tonumber(A.rounds) or 5
local step_timeout = tonumber(A.step_timeout) or 3600
local HOME = os.getenv("HOME")

local function expand(path)
  path = path:gsub("^~", HOME)
  if path:sub(1, 1) ~= "/" then path = cwd .. "/" .. path end
  return (path:gsub("/+$", ""))
end

local function is_dir(path) return sh({ "test", "-d", path }) end
local function on_disk(path) return sh({ "test", "-e", path }) end

local idea = A.idea
if A.idea_file then
  idea = read(expand(A.idea_file))
  if not idea then fail("cannot read idea_file " .. A.idea_file) end
end
if idea and idea:match("^%s*$") then idea = nil end

local plan = A.plan and A.plan ~= "" and expand(A.plan) or nil
if plan and not on_disk(plan) then fail("plan not found: " .. plan) end
if not idea and not plan then fail('pass idea="...", idea_file=PATH or plan=PATH') end

-- Context: explicit paths, plus any existing /… or ~/… path mentioned in the idea.
local context, seen = {}, {}
local function add_context(path)
  path = expand(path)
  if not seen[path] and path ~= plan and on_disk(path) then
    seen[path] = true
    context[#context + 1] = path
  end
end
local given = A.context or {}
if type(given) == "string" then
  local list = {}
  for line in given:gmatch("[^\n]+") do list[#list + 1] = line:match("^%s*(.-)%s*$") end
  given = list
end
for _, path in ipairs(given) do if path ~= "" then add_context(path) end end
for token in (idea or ""):gmatch("[~/][^%s`'\"<>]+") do
  add_context((token:gsub("[%.,;:!?%)%]]+$", "")))
end

-- The agents run in <root>: the git root of the plan / first context path / cwd, else that folder.
local base = plan or context[1] or cwd
if not is_dir(base) then base = base:match("^(.*)/[^/]*$") end
local in_git, top = sh({ "git", "rev-parse", "--show-toplevel" }, base)
local root = in_git and top or base

local run_id = os.date("%Y%m%d-%H%M%S")
local rel = ".rex-loop/brainstorm-" .. run_id
local dir = root .. "/" .. rel
local mk = rex.exec({ "mkdir", "-p", dir })
if not mk or not mk.ok then fail("cannot create " .. dir) end

-- Keep run artefacts out of git without touching .gitignore.
if in_git then L.exclude_run_dirs(root) end

-- The brief both agents start from: the request, the plan to improve, and what to read.
local brief = { plan and "# Improve an existing plan" or "# Idea", "" }
if plan then
  brief[#brief + 1] = "The plan to analyze and improve: `" .. plan .. "`" ..
    (is_dir(plan) and " (a folder: its documents and its folder structure are both part of the plan)." or ".")
  brief[#brief + 1] = ""
end
if idea then
  brief[#brief + 1] = plan and "The request, with focus for the analysis:" or "The request:"
  brief[#brief + 1] = ""
  brief[#brief + 1] = idea
  brief[#brief + 1] = ""
end
if #context > 0 then
  brief[#brief + 1] = "Context to read (codebases, existing docs):"
  for _, path in ipairs(context) do brief[#brief + 1] = "- `" .. path .. "`" end
end
write(dir .. "/idea.md", table.concat(brief, "\n") .. "\n")

status("working", "run folder: " .. dir)

-- dry_run=true: stop before any pane is touched; shows what the brief and run folder resolved to.
if A.dry_run then
  status("done", "dry run: brief written to " .. dir .. "/idea.md")
  return { run_dir = dir, root = root, plan = plan, context = context }
end

-- ----------------------------------------------------------------- panes --

local function agent_block(cmd, label) return L.agent_block(cmd, label, root) end

-- Every run gets fresh agents, so nothing from an earlier conversation leaks in. They go
-- above this script's own log pane (the action opens that in a new tab), side by side.
local log_id = os.getenv("REX_BLOCK")
local claude_id, codex_id
if log_id then
  local s, err = rex.session.new_split{
    anchor_id = log_id, direction = "vertical", side = "before", ratio = 0.8, -- agents get the top 4/5
    layout = rex.layout.horizontal(0.5, -- equal halves: both agents do the same work
      agent_block(A.claude_cmd or "claude", "brainstorm-claude"),
      agent_block(A.codex_cmd or "codex", "brainstorm-codex")),
  }
  if err then fail(err) end
  claude_id, codex_id = s.block_ids[1], s.block_ids[2]
else
  local w, err = rex.session.new_window{
    window_label = "brainstorm",
    layout = rex.layout.horizontal(0.5,
      agent_block(A.claude_cmd or "claude", "brainstorm-claude"),
      agent_block(A.codex_cmd or "codex", "brainstorm-codex")),
  }
  if err then fail(err) end
  claude_id, codex_id = w.block_ids[1], w.block_ids[2]
end

local claude = L.agent(claude_id, "Claude", true)
local codex = L.agent(codex_id, "Codex", true)
local wait_ready, send, first_word = L.wait_ready, L.send, L.first_word

-- Wait until every waits[i].file (in the run folder) exists; returns their contents.
local function wait_files(waits)
  local abs = {}
  for i, w in ipairs(waits) do abs[i] = { agent = w.agent, path = dir .. "/" .. w.file } end
  return L.wait_files(abs, step_timeout)
end

-- --------------------------------------------------------------- prompts --

-- Absolute paths: a reused pane may have been started in another folder.
local function p(name) return "`" .. dir .. "/" .. name .. "`" end

local RULES = table.concat({
  "Rules for this brainstorm:",
  "- Do NOT modify, create or delete any file outside " .. p("") .. ".",
  "- Read everything the brief points at" .. (plan and " (the plan, its folder structure, any context)" or "") ..
    ", and any other code or docs that help. Read; don't change.",
  "- Do NOT commit, push, or run anything with side effects.",
  plan
    and "- Write in plain, direct prose. Number your proposed improvements I1, I2, … so they can be compared point by point."
    or "- Write in plain, direct prose. Number your key decisions D1, D2, … so they can be compared point by point.",
}, "\n")

-- What the agents produce: an approach to a new idea, or improvements to an existing plan.
local WORK = plan and "proposal" or "approach"

local function step_file(name, lines)
  write(dir .. "/" .. name, table.concat(lines, "\n"))
  return dir .. "/" .. name
end

local function ask(b, file, what)
  send(b, "Read " .. file .. " and follow its instructions exactly.")
  status("working", b.name .. ": " .. what)
end

local function other(b) return b == claude and codex or claude end
local function key(b) return b == claude and "claude" or "codex" end

-- -------------------------------------------------------------------- run --

wait_ready(claude)
wait_ready(codex)

-- 1. Both work out an approach (or analyze the plan), independently and at the same time.
local FIRST = plan and {
  "Analyze the existing plan described in " .. p("idea.md") .. " and propose how to improve it. Another",
  "agent is doing the same thing independently right now; you will compare notes afterwards.",
  "",
  RULES,
  "",
  "Read the whole plan first, including its folder structure, then write your proposal to PROPOSAL with:",
  "1. **Understanding** — what the plan sets out to do, in a few lines.",
  "2. **Strengths** — what is sound and should stay as it is.",
  "3. **Weaknesses** — gaps, risks, contradictions, over- or under-engineering, structure that won't hold up.",
  "4. **Proposed improvements** — I1, I2, …: each change, where it applies (document, section or folder),",
  "   why it is better, and what it costs. Most important first.",
  "5. **Open questions** — what the plan's author should decide.",
} or {
  "Work out how you would approach the idea in " .. p("idea.md") .. ". Another agent is doing the same",
  "thing independently right now; you will compare notes afterwards.",
  "",
  RULES,
  "",
  "Write your approach to PROPOSAL with these sections:",
  "1. **Goal** — the problem as you understand it, and what a good outcome looks like.",
  "2. **Key decisions** — D1, D2, …: each decision, what you chose, and why.",
  "3. **Alternatives rejected** — what you considered and why you didn't pick it.",
  "4. **Plan** — the steps, in order.",
  "5. **Risks and open questions.**",
}
for _, b in ipairs({ claude, codex }) do
  local k = key(b)
  local lines = { "# Brainstorm: your " .. WORK, "" }
  for _, l in ipairs(FIRST) do lines[#lines + 1] = (l:gsub("PROPOSAL", function() return p(k .. ".md") end)) end
  for _, l in ipairs({
    "",
    "Then show the user a short summary of your " .. WORK .. " in this session.",
    "As the very last action, create " .. p("approach-" .. k .. ".done") .. " containing `DONE`.",
  }) do lines[#lines + 1] = l end
  ask(b, step_file("01-approach-" .. k .. ".md", lines), plan and "analyzing the plan" or "working out an approach")
end
wait_files({ { agent = claude, file = "approach-claude.done" }, { agent = codex, file = "approach-codex.done" } })
for _, k in ipairs({ "claude", "codex" }) do write(dir .. "/" .. k .. "-0-initial.md", read(dir .. "/" .. k .. ".md") or "") end

-- 2. Swap approaches; each polishes its own with whatever in the other's is better.
for _, b in ipairs({ claude, codex }) do
  local k, o = key(b), key(other(b))
  ask(b, step_file("02-polish-" .. k .. ".md", {
    "# Brainstorm: polish with your colleague's ideas",
    "",
    "Your " .. WORK .. " is " .. p(k .. ".md") .. ". Your colleague (" .. other(b).name .. ") worked out their own in",
    p(o .. "-0-initial.md") .. ". Read it carefully.",
    "",
    RULES,
    "",
    "Improve your " .. WORK .. " in " .. p(k .. ".md") .. " (edit it in place) by adopting anything from your",
    "colleague's " .. WORK .. " that is genuinely better: " ..
      (plan and "an improvement you missed, a weakness you overlooked, a cheaper fix." or "a stronger decision, a risk you missed, a simpler step."),
    "Don't adopt things just to agree; keep your own choice where you still think it's better.",
    "",
    "Add a final section **Adopted from " .. other(b).name .. "** listing what you took over and why",
    "(or \"nothing\" with a reason).",
    "",
    "As the very last action, create " .. p("polish-" .. k .. ".done") .. " containing `DONE`.",
  }), "polishing with " .. other(b).name .. "'s ideas")
end
wait_files({ { agent = claude, file = "polish-claude.done" }, { agent = codex, file = "polish-codex.done" } })
for _, k in ipairs({ "claude", "codex" }) do write(dir .. "/" .. k .. "-1-polished.md", read(dir .. "/" .. k .. ".md") or "") end

-- 3. Debate: Claude diffs both approaches and questions every mismatch; Codex answers.
local agreed, last_round = false, 0
for r = 1, rounds do
  last_round = r
  local prev = r == 1 and {
    "Both " .. WORK .. "s have just been polished with each other's ideas.",
  } or {
    "This is debate round " .. r .. ". Your previous questions are " .. p("debate-" .. (r - 1) .. "-claude.md"),
    "and Codex's answers are " .. p("debate-" .. (r - 1) .. "-codex.md") .. ". First weigh each answer honestly:",
    "where Codex's argument convinces you, change " .. p("claude.md") .. " accordingly and say so.",
  }
  local claude_lines = {
    "# Brainstorm debate, round " .. r .. " of " .. rounds .. ": question the differences",
    "",
  }
  for _, l in ipairs(prev) do claude_lines[#claude_lines + 1] = l end
  for _, l in ipairs({
    "",
    RULES,
    "",
    "Compare your " .. WORK .. " " .. p("claude.md") .. " with Codex's current " .. WORK .. " " .. p("codex.md") .. ",",
    (plan and "assessment by assessment and improvement by improvement" or "decision by decision and step by step") ..
      ". List every point where they still differ in substance, including what only one of you proposes",
    "(ignore wording and ordering that doesn't change the outcome).",
    "",
    "Write " .. p("debate-" .. r .. "-claude.md") .. ". For each mismatch, a section with:",
    "- **What differs:** what Codex proposes vs what you propose.",
    "- **Question to Codex:** ask it directly why it would do it its way instead of yours.",
    "- **My arguments:** why you chose your way, with concrete reasons (cost, risk, simplicity, evidence).",
    r > 1 and "Start the file with a short **Conceded** list: points from Codex's last answers that changed your " .. WORK .. "." or "",
    "",
    "As the very last action, create " .. p("debate-" .. r .. "-claude.done") .. " whose first line is exactly",
    "`AGREED` (no substantive differences left) or `MISMATCHES`.",
  }) do claude_lines[#claude_lines + 1] = l end
  ask(claude, step_file("03-debate-" .. r .. "-claude.md", claude_lines), "debate round " .. r .. ": comparing and asking")
  local cdone = wait_files({ { agent = claude, file = "debate-" .. r .. "-claude.done" } })
  if first_word(cdone) == "AGREED" then
    agreed = true
    status("working", "round " .. r .. ": Claude finds no remaining differences")
    break
  end

  ask(codex, step_file("04-debate-" .. r .. "-codex.md", {
    "# Brainstorm debate, round " .. r .. " of " .. rounds .. ": answer Claude",
    "",
    "Claude compared your " .. WORK .. " " .. p("codex.md") .. " with its own " .. p("claude.md") .. " and asks you about",
    "every difference in " .. p("debate-" .. r .. "-claude.md") .. ".",
    "",
    RULES,
    "",
    "Write " .. p("debate-" .. r .. "-codex.md") .. ". Answer each question in its own section:",
    "- **Concede** if Claude's arguments are better: say why, and update " .. p("codex.md") .. " to match.",
    "- **Hold** if you still think your way is better: answer Claude's question with your concrete reasons,",
    "  and respond to Claude's arguments directly (which ones don't hold, and why).",
    "Be honest in both directions: don't concede to be agreeable, don't hold out of stubbornness.",
    "",
    "As the very last action, create " .. p("debate-" .. r .. "-codex.done") .. " whose first line is exactly",
    "`AGREED` (you conceded every point) or `OPEN` (you hold at least one).",
  }), "debate round " .. r .. ": answering")
  local xdone = wait_files({ { agent = codex, file = "debate-" .. r .. "-codex.done" } })
  if first_word(xdone) == "AGREED" then
    agreed = true
    status("working", "round " .. r .. ": Codex concedes the remaining points")
    break
  end
end

-- 4. Claude presents the result, with Codex's remaining disagreements listed separately.
local last_answer = exists(dir .. "/debate-" .. last_round .. "-codex.md")
  and ("Codex's last answers are " .. p("debate-" .. last_round .. "-codex.md") .. "; weigh them first and update " ..
       p("claude.md") .. " where they convince you.")
  or "Codex has not answered since your last comparison."
ask(claude, step_file("05-final.md", {
  "# Brainstorm: final " .. WORK,
  "",
  (agreed and "You and Codex reached agreement" or ("The debate ended after " .. rounds .. " rounds without full agreement")) .. ".",
  last_answer,
  "The full history is in " .. p("") .. " (initial and polished versions, and every debate round).",
  "",
  RULES,
  "",
  "Write " .. p("final.md") .. " with:",
  plan and "1. **Recommended improvements** — every improvement you recommend, agreed or not, most important first:"
    or "1. **Final approach** — the complete approach as it stands now (goal, key decisions with reasons, plan,",
  plan and "   what to change, where (document, section or folder), and why. Readable on its own without the history."
    or "   risks), readable on its own without the history.",
  "2. **Where Codex still disagrees** — a separate list: for each point, Codex's position and argument,",
  "   and why you kept yours. Write \"None\" if you agree on everything.",
  "3. **How it got here** — a few lines: what each of you adopted from the other and which debates moved it.",
  "",
  "Then present the final " .. WORK .. " and the disagreements to the user in this session.",
  "As the very last action, create " .. p("final.done") .. " containing `DONE`.",
}), "writing the final " .. WORK)
wait_files({ { agent = claude, file = "final.done" } })

-- Once Codex has agreed there's nothing left to ask it, so its pane goes; it stays open when it
-- still disagrees, for follow-up questions.
if agreed then
  local closed, err = L.close_block(codex_id)
  if closed then codex_id = nil else status("working", "could not close the Codex pane: " .. tostring(err)) end
end

-- 5. Claude turns final.md into a page, and it opens in a browser pane beside the agents.
local html, browser_id = nil, nil
local has_browser = sh({ "sh", "-c", "command -v terminal-browser" })
if A.html == false or A.html == "false" then
  -- skipped on request
elseif not has_browser then
  status("working", "terminal-browser not found: skipping the HTML page")
else
  ask(claude, step_file("06-html.md", {
    "# Brainstorm: present the final " .. WORK .. " as a page",
    "",
    RULES,
    "",
    "Turn " .. p("final.md") .. " into one self-contained HTML page at " .. p("final.html") .. ":",
    "- Keep the text of final.md unchanged; only the presentation is new.",
    "- No external resources (fonts, scripts, images, CDNs): inline CSS only, no JavaScript needed.",
    "- Follow the system light or dark setting (`prefers-color-scheme`), with colours as CSS variables.",
    "- A sticky bar with links to the main sections, and a contents list after the introduction.",
    "- Each numbered " .. (plan and "improvement (I1, …)" or "decision (D1, …)") ..
      " as its own card with an anchor; references such as \"(" .. (plan and "I4" or "D4") .. ")\" link to it.",
    "- \"Where Codex still disagrees\" stands out visually, even when it says \"None\".",
    "- Readable in a narrow pane (about 600px wide) with no horizontal scrolling.",
    "",
    "Don't open the page yourself: it opens in a browser pane next to you once you're done.",
    "As the very last action, create " .. p("html.done") .. " containing `DONE`.",
  }), "writing the HTML page")
  wait_files({ { agent = claude, file = "html.done" } })
  html = dir .. "/final.html"
  if not exists(html) then fail("Claude finished without writing " .. html) end
  -- In Codex's place when it's closed, else beside it taking most of its column (the page needs
  -- the width).
  local s, err = rex.session.new_split{
    anchor_id = codex_id or claude_id, direction = "horizontal", side = "after", ratio = codex_id and 0.65 or 0.5,
    layout = rex.layout.block{
      flavor = L.SHELL,
      label = "final.html",
      options = { command = { "/usr/bin/env", "PATH=" .. L.agent_path(), "sh", "-c", 'exec terminal-browser open "$0"', html }, cwd = dir },
    },
  }
  if err then fail(err) end
  browser_id = s.block_ids[1]
end

local summary = agreed
  and ("brainstorm finished: Claude and Codex agree (" .. (html or dir .. "/final.md") .. ")")
  or ("brainstorm finished after " .. rounds .. " rounds; Codex still disagrees on some points (" .. (html or dir .. "/final.md") .. ")")
status("done", summary)
return { run_dir = dir, agreed = agreed, rounds = last_round, claude = claude_id, codex = codex_id, html = html, browser = browser_id }
