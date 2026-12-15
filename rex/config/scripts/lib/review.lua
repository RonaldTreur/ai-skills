-- lib/review.lua — the review loop's steps: Claude implements + self-reviews, Codex reviews
-- adversarially, Claude fixes, repeat (max `rounds` Codex reviews). Used by review-loop.lua and
-- issue-queue.lua:
--
--   local verdict = dofile(SCRIPTS .. "/lib/review.lua")(L, {
--     claude = L.agent(...), codex = L.agent(...),   -- both running, cwd = the repo/worktree
--     dir = "/abs/run/folder", rel = ".rex-loop/<run>",  -- rel: the run folder relative to the agents' cwd
--     base = "<commit>", rounds = 2, step_timeout = 7200,
--     skip_impl = false,     -- true: only review/fix the current diff
--     may_block = false,     -- true: Claude may refuse a task it can't build as written (verdict BLOCKED)
--     task_hint = nil,       -- extra line for the implement step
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

  local function step_file(name, body)
    L.write(o.dir .. "/" .. name, body)
    return rel .. "/" .. name
  end

  local function ask(b, what, file)
    L.send(b, "Read " .. file .. " and follow its instructions exactly.")
    L.status("working", what .. ": " .. file)
  end

  local function wait(b, name) return L.wait_files({ { agent = b, path = o.dir .. "/" .. name } }, o.step_timeout) end

  if not o.skip_impl then
    ask(claude, "Claude implementing", step_file("01-implement.md", table.concat({
      "# Implement",
      "",
      "Implement the task in `" .. rel .. "/task.md` in this repository.",
      o.task_hint or "",
      "",
      "1. Implement it fully, following the repo's conventions; add/update tests and run them.",
      "2. Then self-review your own change critically: " .. DIFF,
      "   Fix everything you find (correctness, edge cases, security, tests, naming, dead code).",
      "3. Do NOT commit or push. Leave the changes in the working tree.",
      "4. Write a short summary of what you built and what your self-review changed to `" .. rel .. "/impl.md`.",
      o.may_block and ("   If the task can't be built as written (it needs a decision from a person, or a missing\n" ..
        "   prerequisite), change nothing and explain what is needed in `" .. rel .. "/impl.md` instead.") or "",
      "5. As the very last action, create the file `" .. rel .. "/impl.done` containing " ..
        (o.may_block and "`DONE`, or `BLOCKED` if you couldn't build it." or "`DONE`."),
    }, "\n")))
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
        (o.skip_impl and "" or " (its notes: `" .. rel .. "/impl.md`)") .. ".",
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
    verdict = L.first_word(wait(codex, "review-" .. r .. ".done")) or "ISSUES"
    if verdict == "CLEAN" then
      L.status("working", "Codex review " .. r .. ": clean")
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
    wait(claude, "fix-" .. r .. ".done")
  end
  return verdict, ran
end
