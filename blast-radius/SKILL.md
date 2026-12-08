---
name: blast-radius
description: Find what a change could break beyond its diff and prove it safe by running code. Use for "what could this break", a small diff you do not trust, or the merge-risk part of a PR.
---

# Blast radius

Find what a change breaks somewhere else, before it ships. Listing the callers is not the job; a search does that in a second. The job is the breakage a search does not show.

A writeup that sounds right reads as convincing whether or not it is true. Hand back proof, not the writeup.

## Proof ladder

For each fact the safety depends on, get as far down as is cheap and say where you stopped.

1. Said so. Worth nothing alone.
2. Pointed at the line: a real `file:line`, or the library's own source.
3. Walked the bad case step by step and it does not reach.
4. Ran it: a script or test that calls the real code and fails loud if you are wrong.
5. Reproduced it in the running app.

Rung 4 is usually one small script that imports the same library the app ships and calls the exact function in question.

## Steps

1. **Read the change**: the diff, the symbols it adds, changes and deletes, and what it now does differently, including what the diff does not spell out.
2. **Find the one fact it is safe because of.** Most changes that look risky are safe because of a single fact, such as "this call only drops cache entries that are already dead". If it holds, most risky cases clear at once. Spend the time here, not on a long list of maybes.
3. **Look where the search stops.** Read the source of the library you call, at its pinned version and with any local patch. Work out when things run: async ordering, teardown, retries. Follow what a symbol search misses: the JSON an API returns, a stored column, a wire format, another language reading the same bytes, a feature flag, a consumer three hops downstream.
4. **Grade each risk** with a real chance of happening and a real cost. Keep the ones you confirmed; list the ones you checked and cleared separately. A search that finds nothing is an answer.
5. **Prove the one fact** as far as is cheap, rung 4 where you can, and keep the output.

## Hand back

- **What it does**, including the part that is not obvious.
- **The one fact it is safe because of**, the rung reached, and the proof. Write "unproven" when you did not run it.
- **Risks**: how each breaks, the `file:line`, how likely, how bad, how to check.
- **Cleared**: what you checked and why it is fine.
- **Before you merge**: the cheapest test or repro that would catch the real bug, including the script you wrote.

Strip anything private before the result goes somewhere public.
