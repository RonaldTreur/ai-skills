-- lib/agents.lua — what the loop scripts share: logging and Rex status, files and commands,
-- and driving Claude/Codex TUI panes. Load it with the script's app name:
--
--   local L = dofile(SCRIPTS .. "/lib/agents.lua")("review-loop")

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

return function(app)
  local L = { TERMINAL = TERMINAL, SHELL = SHELL }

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
  function L.status(state, msg)
    io.write(string.format("\27]7501;state=%s:app=%s:msg=%s\27\\", state, app, b64(msg)))
    print(os.date("%H:%M:%S") .. "  " .. msg)
    io.flush()
  end

  function L.fail(msg)
    L.status("error", msg)
    error(msg, 0)
  end

  -- ------------------------------------------------------------ files, commands --

  function L.exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
  end

  function L.read(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
  end

  function L.write(path, s)
    local f = assert(io.open(path, "w"))
    f:write(s)
    f:close()
  end

  -- Agents need the PATH of an interactive shell: tools like nvm are set up in ~/.zshrc, which
  -- neither `sh -c` nor a plain login shell reads. Running the agent *inside* an interactive shell
  -- isn't safe (oh-my-zsh may prompt to update and swallow the first instruction), so ask that shell
  -- for its PATH once, without a terminal, and start the agents directly with it.
  local agent_path
  function L.agent_path()
    if not agent_path then
      local r = rex.exec({ "/usr/bin/env", "DISABLE_AUTO_UPDATE=true", os.getenv("SHELL") or "/bin/zsh", "-lic",
        'printf "%s" "__PATH__${PATH}__END__"' }, { timeout = 30 })
      agent_path = r and r.stdout and r.stdout:match("__PATH__(.-)__END__") or os.getenv("PATH")
    end
    return agent_path
  end

  -- Run a command (with the agents' PATH, so gh and friends are found). Returns ok, stdout, stderr.
  function L.sh(argv, cwd, timeout)
    local full = { "/usr/bin/env", "PATH=" .. L.agent_path() }
    for _, a in ipairs(argv) do full[#full + 1] = a end
    local r, err = rex.exec(full, { cwd = cwd, timeout = timeout or 30 })
    if r == nil then L.fail(err) end
    return r.ok, (r.stdout or ""):gsub("%s+$", ""), (r.stderr or ""):gsub("%s+$", "")
  end

  -- Like sh, but a failure stops the script.
  function L.must(argv, cwd, timeout)
    local ok, out, err = L.sh(argv, cwd, timeout)
    if not ok then L.fail(table.concat(argv, " ") .. ": " .. (err ~= "" and err or out)) end
    return out
  end

  -- Why a command can fail while nothing is wrong with what it was asked to do: the network or
  -- GitHub can't be reached, or the key agent that signs commits is locked.
  local PASSES = {
    "could not resolve host", "couldn't resolve host", "no such host", "network is unreachable", "timed out", "timeout",
    "connection re", "connection closed", "failed to connect", "error connecting", "dial tcp", "tls handshake",
    "unexpected eof", "unable to access", "remote end hung up", "http 5%d%d", "bad gateway", "service unavailable",
    "rate limit", "temporar", "failed to sign", "1password", "agent refused",
  }
  function L.passes(text)
    text = (text or ""):lower()
    for _, p in ipairs(PASSES) do if text:find(p) then return true end end
    return false
  end

  -- Like sh, for a command that needs the network or signs a commit. While it fails for a reason
  -- that passes (see above, or it gave no answer in time), wait and try again, for up to `patience`
  -- seconds (default an hour). Returns ok, stdout, stderr, and true when the patience ran out.
  function L.eventually(argv, cwd, timeout, patience)
    local name = table.concat(argv, " ", 1, math.min(#argv, 3))
    local deadline, pause, told = os.time() + (patience or 3600), 15, false
    while true do
      local full = { "/usr/bin/env", "PATH=" .. L.agent_path() }
      for _, a in ipairs(argv) do full[#full + 1] = a end
      local r, cant = rex.exec(full, { cwd = cwd, timeout = timeout or 30 })
      if r == nil then L.fail(cant) end
      local out, err = (r.stdout or ""):gsub("%s+$", ""), (r.stderr or ""):gsub("%s+$", "")
      if r.ok then
        if told then L.status("working", name .. " works again") end
        return true, out, err
      end
      if r.timed_out and err == "" then err = "no answer within " .. (timeout or 30) .. "s" end
      local why = err ~= "" and err or out
      if not (r.timed_out or L.passes(why)) then return false, out, err end
      if os.time() >= deadline then return false, out, err, true end
      if not told then
        L.status("blocked", name .. " fails (" .. (why:match("^[^\n]*") or "") .. "); trying again until it works")
        told = true
      end
      rex.sleep(pause)
      pause = math.min(pause * 2, 300)
    end
  end

  -- Like must, with the waiting of `eventually`. When the patience runs out, L.gave_up is set: the
  -- cause is the machine or the network, not the work in hand.
  function L.must_eventually(argv, cwd, timeout, patience)
    local ok, out, err, gave_up = L.eventually(argv, cwd, timeout, patience)
    if not ok then
      if gave_up then L.gave_up = true end
      L.fail(table.concat(argv, " ") .. ": " .. (err ~= "" and err or out))
    end
    return out
  end

  -- Keep run folders out of git without touching .gitignore (info/exclude covers every worktree).
  function L.exclude_run_dirs(repo)
    local _, gitdir = L.sh({ "git", "rev-parse", "--git-common-dir" }, repo)
    if gitdir:sub(1, 1) ~= "/" then gitdir = repo .. "/" .. gitdir end
    local excl = gitdir .. "/info/exclude"
    if not ("\n" .. (L.read(excl) or "")):find("\n%.rex%-loop/") then
      local f = io.open(excl, "a")
      if f then f:write("\n.rex-loop/\n") f:close() end
    end
  end

  -- ---------------------------------------------------------------------- panes --

  function L.agent_block(cmd, label, cwd)
    return rex.layout.block{
      flavor = SHELL,
      label = label,
      options = { command = { "/usr/bin/env", "PATH=" .. L.agent_path(), "sh", "-c", "exec " .. cmd }, cwd = cwd },
    }
  end

  function L.find_block(label)
    local res = rex.session.list_blocks{}
    for _, b in ipairs(res and res.blocks or {}) do
      if b.label == label and b.placement == "placed" then return b.block_id end
    end
  end

  function L.close_block(id)
    local sid = type(rex.session_id) == "function" and rex.session_id() or rex.session_id
    local _, err = rex.call("block.close", { block_id = id, session_id = sid })
    return err == nil, err
  end

  -- An agent: { id, name, started }. `started` means we launched it and must wait for it to boot.
  function L.agent(id, name, started) return { id = id, name = name, started = started } end

  -- rex.block(...) handles aren't callable in Rex 1.0.1, so call block methods directly.
  local function bcall(b, method, args)
    args = args or {}
    args.block_id = b.id
    return rex.block.call(TERMINAL, method, args)
  end
  L.bcall = bcall

  function L.screen(b)
    local r = bcall(b, "format", { area = { from = { tag = "active", x = 0, y = 0 } } })
    return r and r.content or ""
  end

  -- Fail fast, with the agent's last words, if its process has exited (e.g. command not found)
  -- or its pane is gone (a pane whose program exits may close with it).
  function L.check_alive(b)
    -- On a busy machine one status request can time out while the pane is fine, so only a pane
    -- that stays unreachable for about a minute counts as gone.
    local pr, err
    for attempt = 1, 6 do
      pr, err = bcall(b, "process")
      if pr ~= nil or not err then break end
      if attempt < 6 then rex.sleep(10) end
    end
    if pr == nil and err then L.fail(b.name .. "'s pane is gone (" .. tostring(err) .. ")") end
    if pr and pr.last_exit then
      local last = L.screen(b):gsub("%s+$", ""):match("([^\n]*)$") or ""
      L.fail(string.format("%s exited (code %s): %s", b.name, tostring(pr.last_exit.exit_code), last))
    end
  end

  -- Startup questions an agent asks before it takes instructions. Typing into one would answer it
  -- (Enter on Claude's folder-trust question means "No, exit"), so a person has to.
  local QUESTIONS = { "[Tt]rust this folder", "Do you trust", "Folder access", "Update now", "Would you like to update" }
  local function question(s)
    for _, q in ipairs(QUESTIONS) do if s:find(q) then return q end end
  end

  -- A freshly started TUI is "ready" once its screen has content and stops changing.
  function L.wait_ready(b)
    if not b.started then return end
    L.status("working", "waiting for " .. b.name .. " to start")
    rex.sleep(3)
    local prev, stable, deadline, asking = nil, 0, os.time() + 90, false
    while os.time() < deadline do
      L.check_alive(b)
      local s = L.screen(b)
      if question(s) then
        if not asking then L.status("blocked", b.name .. " asks a question at startup; answer it in its pane") end
        asking, stable, deadline = true, 0, os.time() + 3600 -- give the person time
      else
        if asking then L.status("working", "waiting for " .. b.name .. " to start") asking = false end
        if #s:gsub("%s", "") > 20 and s == prev then stable = stable + 1 else stable = 0 end
        if stable >= 2 then return end
      end
      prev = s
      rex.sleep(1.5)
    end
    L.fail(b.name .. " did not become ready" .. (asking and " (its startup question wasn't answered)" or " within 90s"))
  end

  -- The last few non-empty lines of an agent's screen, which is where its input box sits.
  function L.input_area(b)
    local lines = {}
    for line in (L.screen(b) .. "\n"):gmatch("(.-)\n") do
      if line:find("%S") then lines[#lines + 1] = line end
    end
    return table.concat(lines, "\n", math.max(1, #lines - 5))
  end

  function L.send(b, text)
    -- Text first, Enter separately: a TUI may treat text+CR in one write as a paste
    -- and not submit it.
    local _, err = bcall(b, "write", { data = text })
    if err then L.fail(err) end
    rex.sleep(1)
    -- A TUI can still take that Enter for a line break, which leaves the instruction in its input
    -- box and the run waiting for an answer that never comes. So press Enter again while the text
    -- is still there and the agent isn't working. Enter on an empty input box does nothing.
    local start = text:sub(1, 24)
    for attempt = 1, 4 do
      _, err = bcall(b, "write", { data = "\r" })
      if err then L.fail(err) end
      rex.sleep(attempt * 2)
      local area = L.input_area(b)
      if not area:find(start, 1, true) or area:find("esc to interrupt", 1, true) then return end
    end
    L.status("working", b.name .. " may not have taken its instruction; check its pane")
  end

  -- An agent can end its turn before it has written its file, and then nothing happens until the
  -- step times out. A screen that stays the same for ten minutes, on an agent that isn't working
  -- or asking for anything, is taken for that. The agent is reminded, twice at most.
  local QUIET, REMINDERS = 600, 2
  local function remind_if_quiet(w, blocked)
    local now = os.time()
    if now - (w.looked or 0) < 30 then return end
    w.looked = now
    local s = L.screen(w.agent)
    if s == "" then return end
    if s ~= w.screen or blocked then w.screen, w.quiet_since = s, now return end
    if now - w.quiet_since < QUIET or (w.reminded or 0) >= REMINDERS then return end
    if question(s) or L.input_area(w.agent):find("esc to interrupt", 1, true) then return end
    w.reminded, w.quiet_since = (w.reminded or 0) + 1, now
    L.status("working", w.agent.name .. " went quiet before finishing; reminding it")
    L.send(w.agent, "You stopped before creating " .. w.path .. ". If you are waiting for something you started, " ..
      "keep waiting. Otherwise continue the task you were given and finish it, and create that file as the " ..
      "very last action, as your instructions say.")
  end

  -- Wait until every waits[i].path exists (agents may be working at once). Surfaces "blocked"
  -- (permission prompts) from each agent and reminds one that went quiet. Returns the files' contents.
  function L.wait_files(waits, timeout)
    local deadline, blocked_before = os.time() + (timeout or 7200), {}
    while os.time() < deadline do
      local all = true
      for _, w in ipairs(waits) do
        if not L.exists(w.path) then
          all = false
          L.check_alive(w.agent)
          local ps, blocked = bcall(w.agent, "program_status"), false
          for _, rec in ipairs(ps and ps.records or {}) do
            if rec.state == "blocked" then blocked = true end
          end
          if blocked and not blocked_before[w.agent] then L.status("blocked", w.agent.name .. " is waiting for you") end
          if not blocked and blocked_before[w.agent] then L.status("working", w.agent.name .. " resumed") end
          blocked_before[w.agent] = blocked
          remind_if_quiet(w, blocked)
        end
      end
      if all then
        rex.sleep(1)
        local out = {}
        for i, w in ipairs(waits) do out[i] = L.read(w.path) end
        return unpack(out) -- Rex runs Lua 5.1: no table.unpack
      end
      rex.sleep(3)
    end
    local names = {}
    for _, w in ipairs(waits) do names[#names + 1] = w.agent.name .. " (" .. w.path .. ")" end
    L.fail("timed out waiting for " .. table.concat(names, ", "))
  end

  function L.first_word(s) return (s or ""):match("^%s*(%u+)") end

  return L
end
