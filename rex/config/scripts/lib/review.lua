-- lib/review.lua — the review loop's steps: Claude implements + self-reviews, Codex reviews,
-- Claude fixes, repeat (max `rounds` Codex reviews). Used by review-loop.lua and issue-queue.lua.
--
-- The reviewer uses the `code-review` skill when it has it. The prompts keep the loop from growing
-- the change: a P0 or P1 must name the requirement, repository rule or ordinary use it breaks, a P2 is
-- about the quality of the changed code, P3 and out-of-scope cases are notes that do not block, and
-- the author may decline a finding whose fix costs more than the problem. Without that, each fix adds
-- a promise and the next round attacks it.
--
--
--   local verdict = dofile(SCRIPTS .. "/lib/review.lua")(L, {
--     claude = L.agent(...), codex = L.agent(...),   -- both running, cwd = the repo/worktree
--     dir = "/abs/run/folder", rel = ".rex-loop/<run>",  -- rel: the run folder relative to the agents' cwd
--     base = "<commit>", rounds = 2, step_timeout = 7200,
--     skip_impl = false,     -- true: only review/fix the current diff
--     may_block = false,     -- true: Claude may refuse a task it can't build as written (verdict BLOCKED)
--     task_hint = nil,       -- extra line for the implement step
--     resume = false,        -- true: a step whose instruction file exists was already asked; only wait for it
--   })
--
-- The task is `<dir>/task.md`. Returns "CLEAN", "ISSUES" (findings left after the last round) or
-- "BLOCKED", and the number of review rounds run.

return function(L, o)
  local claude, codex, rel = o.claude, o.codex, o.rel
  local rounds = o.rounds or 2

  local DIFF = string.format(
    "the change set is everything that differs from base commit %s: run `git diff %s` (working tree vs base, " ..
    "committed + uncommitted) and `git status --porcelain` for untracked files.", o.base, o.base)

  -- Write the step's instructions and tell the agent to follow them. When resuming, a step whose
  -- instruction file exists was asked by the run that stopped, so the agent is not asked twice.
  local function ask(b, what, name, body)
    local file = rel .. "/" .. name
    if o.resume and L.exists(o.dir .. "/" .. name) then
      L.status("working", what .. " (asked before the restart): " .. file)
      return
    end
    L.write(o.dir .. "/" .. name, body)
    L.send(b, "Read " .. file .. " and follow its instructions exactly.")
    L.status("working", what .. ": " .. file)
  end

  local function wait(b, name) return L.wait_files({ { agent = b, path = o.dir .. "/" .. name } }, o.step_timeout) end

  if not o.skip_impl then
    ask(claude, "Claude implementing", "01-implement.md", table.concat({
      "# Implement",
      "",
      "Implement the task in `" .. rel .. "/task.md` in this repository.",
      o.task_hint or "",
      "",
      "1. Implement it fully, following the repo's conventions; add/update tests and run them.",
      "   Build what the task asks. Do not add options, guarantees or support for input it does not ask for.",
      "2. Then self-review your own change critically: " .. DIFF,
      "   Fix everything you find (correctness, edge cases, security, tests, naming, dead code).",
      "3. Do NOT commit or push. Leave the changes in the working tree.",
      "4. Write a short summary of what you built and what your self-review changed to `" .. rel .. "/impl.md`.",
      o.may_block and ("   If the task can't be built as written (it needs a decision from a person, or a missing\n" ..
        "   prerequisite), change nothing and explain what is needed in `" .. rel .. "/impl.md` instead.") or "",
      "5. As the very last action, create the file `" .. rel .. "/impl.done` containing " ..
        (o.may_block and "`DONE`, or `BLOCKED` if you couldn't build it." or "`DONE`."),
    }, "\n"))
    local done = wait(claude, "impl.done")
    if o.may_block and L.first_word(done) == "BLOCKED" then
      L.status("working", "Claude: the task can't be built as written")
      return "BLOCKED", 0
    end
  end

  local verdict, ran = "ISSUES", 0
  for r = 1, rounds do
    ran = r
    local prev = ""
    if r > 1 then
      prev = table.concat({
        "",
        "## This is round " .. r,
        "",
        "Your previous review is `" .. rel .. "/review-" .. (r - 1) .. ".md` and the author's response is",
        "`" .. rel .. "/fix-" .. (r - 1) .. ".md`. In this order:",
        "",
        "1. Check each earlier finding. Is it fixed? If the author DISPUTED it, does the rebuttal hold? If the",
        "   author DECLINED it, accept that unless the change then breaks one of the three things above.",
        "2. Judge the size of each fix. A fix that added state, listeners, public API or a new promise larger",
        "   than the problem it solves is itself a finding (the skill calls this layering over symptoms).",
        "   Recommend the smaller way: narrow the promise, document a limitation, or undo the fix. Do not go",
        "   looking for holes in code that should not be there.",
        "3. Then look for anything new. A problem that exists only because of code an earlier fix added must",
        "   say \"Caused by the fix for <finding>\". The usual answer is to simplify or remove that fix, not to",
        "   add to it.",
      }, "\n")
    end
    ask(codex, "Codex review " .. r, "02-review-" .. r .. ".md", table.concat({
      "# Review (round " .. r .. ")",
      "",
      "You are a senior reviewer. Another agent implemented the task in `" .. rel .. "/task.md`" ..
        (o.skip_impl and "" or " (its notes: `" .. rel .. "/impl.md`)") .. ".",
      "Review the change: " .. DIFF,
      "Decide whether the change does what the task asks and is safe to merge. The aim is not to list",
      "everything that could be broken. Read surrounding code as needed and run the tests if useful.",
      "Do NOT modify any source files.",
      "",
      "If you have the `code-review` skill, load it and review with it: its workflow, evidence rules and",
      "severity levels (P0 to P3) apply. Where the skill and this file differ, this file wins: write to the",
      "file named below, do not ask for approval or offer next steps, and let the rules below decide what",
      "blocks. Without the skill, use blocker, major and minor where this file says P0, P1 and P2.",
      "",
      "## What counts as a finding",
      "",
      "P0, P1 and P2 are findings: the author is asked to fix them, and they decide the verdict. P3 is a note.",
      "",
      "A P0 or P1 must name what it breaks:",
      "",
      "- a requirement or acceptance criterion of the task (quote it),",
      "- a rule in the repository's own instructions, such as AGENTS.md or CLAUDE.md (quote it), or",
      "- ordinary use: someone who uses the change as documented loses data, gets a wrong result, a crash or",
      "  a security hole. A test the task asks for that is missing or cannot fail also counts.",
      "",
      "A P2 is about the quality of code this change adds or touches: a code smell, a maintainability",
      "problem or a minor convention violation.",
      "",
      "These are notes at most, whatever their severity looks like: input or usage the task does not ask to",
      "support, misuse by the caller, hardening against rare timing, scale nobody asked for, a test that",
      "could be stricter, and anything the task lists as out of scope. Do not raise a note's severity to",
      "make it a finding.",
      prev,
      "",
      "## What to write",
      "",
      "Write `" .. rel .. "/review-" .. r .. ".md` with two parts:",
      "",
      "- `## Findings`: one section per finding with severity (P0, P1 or P2), file:line, what it breaks or",
      "  what is wrong with the code, a concrete failing scenario for a P0 or P1, how you know (read, ran",
      "  or reproduced), and the smallest fix.",
      "- `## Notes`: one line each. Notes need no fix and do not affect the verdict.",
      "",
      "Skip style nits.",
      "",
      "As the very last action, create `" .. rel .. "/review-" .. r .. ".done` whose first line is exactly",
      "`CLEAN` (no findings; notes are allowed) or `ISSUES`.",
    }, "\n"))
    verdict = L.first_word(wait(codex, "review-" .. r .. ".done")) or "ISSUES"
    if verdict == "CLEAN" then
      L.status("working", "Codex review " .. r .. ": clean")
      break
    end

    ask(claude, "Claude fixing round " .. r, "03-fix-" .. r .. ".md", table.concat({
      "# Fix review findings (round " .. r .. ")",
      "",
      "Codex reviewed your change; findings are in `" .. rel .. "/review-" .. r .. ".md`. Its notes need no action.",
      "Verify each finding against the code and the task, then choose one:",
      "",
      "- FIXED: it is real. Make the smallest change that fixes it. Add a test only for behaviour the task",
      "  asks for.",
      "- DECLINED: it is real, but the fix would cost more than the problem: support for input or usage the",
      "  task does not ask for, or new state, listeners, public API or a new promise. Change no code. If",
      "  users should know, record it as a limitation where the repository keeps those.",
      "- DISPUTED: it is wrong. Change no code and explain why with evidence.",
      "",
      "Before you add a mechanism to answer a finding, try the smaller ways: narrow what the code promises,",
      "document a limitation, or undo an earlier fix that caused the problem. A finding about code that an",
      "earlier fix added usually means that fix was too big.",
      "Do not change public API, events or documented behaviour to answer a finding unless the task needs it.",
      "If you do, say so at the top of the fix notes.",
      "Re-run the tests. Do NOT commit or push.",
      "",
      "Write `" .. rel .. "/fix-" .. r .. ".md` listing each finding as FIXED (what changed, and what it added:",
      "state, listeners, API, tests), DECLINED (why, and where the limitation is recorded) or DISPUTED (why).",
      "As the very last action, create `" .. rel .. "/fix-" .. r .. ".done` containing `DONE`.",
    }, "\n"))
    wait(claude, "fix-" .. r .. ".done")
  end
  return verdict, ran
end
