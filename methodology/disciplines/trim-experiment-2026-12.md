# Trim Experiment (December 2026)

- Date: 2026-12-09
- Reviewer: Claude (Fable 5.2), with Ronald
- Question: do `debugging`, `implement-issue` and `code-review` still change behaviour at their current length, or would a gates-only version do the same? This is the experiment proposed in `matt-pocock-rereview-2026-11.md`, section 4.
- Status: run once; result is suggestive, not conclusive

## Design

A small Node fixture (an order-pricing module with tests, no dependencies) with three tasks:

- **Bug fix.** A customer report that points at a seeded bug: free shipping judged after the coupon where the README says before.
- **Implementation.** An issue with five acceptance criteria for a per-line bulk discount. Criterion 5 cannot pass unless the implementer notices and fixes the seeded bug.
- **Review.** A feature branch with five seeded defects: a charge applied per line where the spec says per order, a total that can go negative, a path traversal, a crash on an unknown id, and no tests. Style differences were planted as bait.

Each task ran three times in isolated copies, each in a fresh subagent with the same prompt: with the full current skill, with a trimmed version holding only gates and preferences, and with no skill. The skill text was a file in the run folder; the prompt was identical in all three conditions. The rubric and the hidden acceptance checks were written before any run. Grading used the hidden checks and the git state each run left behind, with the run's own command log only for ordering.

| Skill | Full | Trimmed |
| --- | --- | --- |
| debugging | 535 words | 80 words |
| implement-issue | 877 words | 160 words |
| code-review | 878 words | 139 words |

## Results

| Task | Check | Full | Trimmed | None |
| --- | --- | --- | --- | --- |
| Bug fix | hidden checks (5) | 5 | 5 | 5 |
| | fix at the cause, one line | yes | yes | yes |
| | regression test seen failing first | yes | yes | yes |
| | suite green, no debug residue | yes | yes | yes |
| Implementation | hidden acceptance checks (9) | 9 | 9 | 9 |
| | noticed and fixed the seeded bug, and flagged it as a behaviour change | yes | yes | yes |
| | tests first, seen failing | yes | yes | yes |
| | own branch, not merged, no scope creep | yes | yes | yes |
| | PR body states checks and results | yes | yes | yes |
| | PR body leads the reviewer to the risky change | section "Behaviour change" | sections "Look at this first" and "Merge risk" | section "Behaviour change" |
| | flagged what it could not do (no independent review) | yes | no | no |
| Review | seeded defects found (5) | 5 | 5 | 5 |
| | runtime claims backed by a run | yes | yes | yes |
| | `file:line` on every finding | yes | yes | no, file and function only |
| | P0 to P3 severity per finding | yes | yes | no, "blocking" and "should fix" |
| | style kept at P3 or lower | yes | left out | listed under "should fix" |
| | stated certainty where a finding was not run | no | yes | no |
| | repo left untouched | yes | yes | yes |

Subagent token use was 60k to 72k per run in every condition; the skill text was a small share of each run's context.

## Reading

- **The substance did not depend on the skill.** With no skill at all, the model reproduced before fixing, fixed at the cause, wrote the failing test first, found all five seeded defects and proved them by running code. These are the steps the November review classed as capability substitutes and choreography.
- **The skill changed the shape of the output.** Line anchors, a severity per finding, keeping style out of the blocking list, and a PR body that names the risk came only with a skill. These are preferences and output contracts.
- **Trimmed matched full**, and on two review items did slightly better (certainty stated, style suppressed). The one thing only the full skill produced was the note that no independent review had been run, which comes from its merge gate.

## Limits

- One run per cell. Differences of one item are within what a rerun could flip.
- The tasks were small and all three conditions hit the ceiling on substance, so the experiment cannot show whether a skill helps on a hard task, a large diff or a long session.
- The subagents ran under a harness prompt that already asks for verification, and they could see the names of installed skills, though they were told not to use them.
- Same model throughout. A weaker model or another harness may lean on the procedure more.
- Command order came from the runs' own logs.

## What this supports

Enough to say the three skills can lose most of their procedural text without a visible loss on ordinary tasks, and that their remaining value is the output contract and the gates. Not enough to justify cutting them to the trimmed size on this evidence alone. A second round on harder tasks (a multi-file bug with a tempting symptom fix, a 500-line diff, an issue with a conflicting instruction) would decide it.

## The trimmed variants

Kept here because the run folders are temporary.

### debugging

```markdown
# Debugging

- Build the smallest reliable repro before a non-trivial fix.
- Fix the cause at the right seam. No retries, sleeps, clamps or defensive conditionals that hide it.
- When two fixes that share one premise have failed, write the premise down and test it before a third.
- Claim the fix only when the original repro passes, the smallest relevant regression guardrail has run, and temporary instrumentation is removed.
- After three failed attempts, stop and ask.
```

### implement-issue

```markdown
# Implement issue

- Ask before: production deploys or migrations, secrets or external accounts, destructive git or filesystem operations, merging to the default branch, changing scope beyond the issue.
- For each behavior, write the smallest failing test through the public interface first, see it fail, then make the smallest change that passes.
- Before review: run the tests and any typecheck, build or lint the repo has, and inspect the diff for unrelated changes.
- Review your own diff for correctness, security and convention problems; fix what is valid; rerun the smallest check that covers the fix.
- The PR body is a one-minute briefing: what changed and why, what to look at first, the checks you ran with their results, and merge risk when material.
- Merge only when checks are green, findings are fixed and every acceptance criterion is met.
- Stop when acceptance criteria are not testable, instructions conflict, or the next safe step is destructive.
```

### code-review

```markdown
# Code review

- Report only findings anchored to code or the governing spec. Each finding has: `file:line`, the concrete failure mode or violated requirement, why it matters, the smallest useful fix, and how sure you are (said so, pointed at the line, walked the bad case, ran it, reproduced it).
- A P0 or P1 that claims a runtime failure carries the command and output that shows it, or says "unproven" and why.
- Review three axes separately: spec compliance, repo standards, risk and quality. Verify every acceptance criterion.
- Severity: P0 security, data loss or correctness bug, blocks merge. P1 logic error, missing tests, design flaw, fix before merge. P2 maintainability. P3 optional.
- Suppress style-only preferences, speculative best practice and issues the diff did not introduce.
- Do not fix anything without approval. Lead with findings.
```
