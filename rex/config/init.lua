-- Rex configuration shared across machines. Reload with `rex config reload`.
-- Source: ai-skills/rex/config/init.lua, symlinked to ~/.config/rex/init.lua by rex/install.sh.
--
-- Machine-specific actions and overrides go in ~/.config/rex/local.lua (not in the repo).
-- It runs before the shared actions and may return a table of overrides:
--   return { review_loop_claude = "claude --model …", review_loop_codex = "codex -m …" }

local HOME = os.getenv("HOME")
local CONFIG_DIR = HOME .. "/.config/rex"
local TERMINAL = "com.superlogical.terminal"
local REVIEW_LOOP = CONFIG_DIR .. "/scripts/review-loop.lua"

local settings = {
  -- Agents the review loop starts (only used when it creates a pane; a reused
  -- `loop-claude` / `loop-codex` pane keeps whatever model it is running).
  review_loop_claude = "claude --model claude-opus-5-5 --effort high",
  review_loop_codex  = "codex -m gpt-6.2-sol -c model_reasoning_effort=high",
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

-- Claude implements + self-reviews, Codex reviews adversarially, Claude fixes; up to `rounds` reviews.
-- Palette: "Review Loop…" (asks for the task; leave it empty to only review the current diff).
-- CLI:     rex do review_loop task="Add retry to FETCH-HTML"
rex.action{
  name        = "review_loop",
  title       = "Review Loop…",
  description = "Claude implements and self-reviews, Codex reviews adversarially, Claude fixes (max 2 rounds).",
  keywords    = "claude codex review implement",
  args        = { task = "string?", rounds = "integer?", skip_impl = "boolean?", base = "string?", cwd = "string?" },
  run         = function(ctx, args)
    local task = args.task
    if task == nil and not args.skip_impl then
      local answer, why = rex.ui.input{
        title       = "Review loop: what should Claude build?",
        placeholder = "Describe the task — leave empty to only review the current diff",
        confirm     = "Start review loop",
        timeout     = 900,
      }
      if answer == nil then return end -- cancelled / no answer
      task = answer
    end

    local params = {
      cwd       = args.cwd or block_pwd(ctx.block_id),
      rounds    = args.rounds,
      base      = args.base,
      claude_cmd = settings.review_loop_claude,
      codex_cmd  = settings.review_loop_codex,
      skip_impl = args.skip_impl or (task == nil or task:match("^%s*$") ~= nil) or nil,
    }
    if not params.skip_impl then params.task = task end
    if not params.cwd then error("can't tell which directory to run in; pass cwd=PATH", 0) end

    -- The loop runs for a long time, longer than an action may, so it runs as a
    -- script in its own small pane below the current one, where its log shows.
    local split, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "vertical",
      side      = "after",
      ratio     = 0.8,
      focus     = false,
      layout    = rex.layout.block{
        flavor  = TERMINAL .. ".shell",
        label   = "review-loop",
        options = {
          cwd     = params.cwd,
          -- login shell so `rex` is on PATH whatever version is installed
          command = { "/bin/zsh", "-lc", 'exec rex do "$0" --args "$1"', REVIEW_LOOP, rex.json.encode(params) },
          exit    = { on_completion = false }, -- keep the log visible afterwards
        },
      },
    }
    if err ~= nil then error(err, 0) end
    return { block_id = split.block_ids[1] }
  end,
}

rex.bind("shift+cmd+r", "review_loop")
