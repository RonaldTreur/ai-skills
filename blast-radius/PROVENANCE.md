# Blast Radius Provenance

## Rebuild Recipe

1. The deliverable is proof, not a writeup: the one fact a change is safe
   because of, proven by running code.
2. A five-rung proof ladder, from "said so" to "reproduced in the running app".
3. Five steps: read the change, find the one fact, look where a symbol search
   stops, grade each risk, prove the fact.
4. A fixed hand-back: what it does, the one fact with its rung, risks, cleared,
   and the cheapest check before merging.
5. Model-invoked, so `code-review` and `write-pr-description` can reach it; it
   is the single home of the ladder.

## pstack

- Source: <https://github.com/cursor/plugins/tree/main/pstack>
- Author: Lauren Tan
- Reviewed ref: `2776ddd2355d6d6c8747d3964600f28daf62f049` (v0.15.36)
- Reviewed file: `skills/blast-radius/SKILL.md`
- License: MIT

What we took: the whole method. The framing that callers are not the job, the
distrust of a convincing writeup, the ladder, the "one fact" step, the search
beyond grep, the confirmed versus cleared split, and the hand-back shape.

How it was adapted: paraphrased and cut from about 700 to about 400 words.
Removed the dependencies on pstack's `how`, `why`, `arena` and `unslop` skills
and the framework-specific examples. Made model-invoked where upstream is
typed-only, because two local skills must reach it.

Rejected: the multi-model arena step for wide changes (harness-bound).

## Local history

On 2026-11-08 the ladder and the "one fact" rule were first folded into
`code-review`, and on 2026-12-08 the author's side into `write-pr-description`.
The same day they moved here so one skill owns the method and both point at it.

See `methodology/ADAPTATION_LOG.md` and
`methodology/disciplines/pstack-review-2026-11.md`.
