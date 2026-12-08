---
name: review-state-changes
description: Review and chart changes to explicit or implicit state machines, transitions, invariants, and event ordering in a PR.
---

# Review state changes

Start from the PR diff or the subsystem named by the user. For a PR, compare base and head. For an explicit machine, start from its definition or generated graph and trace how callers supply events and handle outcomes. For an implicit machine, reconstruct the lifecycle from status writes and guards across handlers, callbacks, timers, storage, and messages. Identify the state owner, events, guards, outcomes, and side effects. Keep states distinct when the same event would behave differently. Note which paths or orderings depend on an external contract.

Summarize what changed in terms a reviewer can judge. Use a small Mermaid statechart whenever branches, event order, or changed paths are easier to see in a diagram. Highlight the changed transitions and include unchanged guards or exits where they explain the behavior. Cite the implementation behind the changed edges and say whether the chart was generated from a machine definition or reconstructed from code. Use a table or sentence when it explains the change clearly.

Write the most important behavioral rule in plain language. For changes involving callbacks, retries, or concurrent actors, consider duplicates, late arrivals, and cancellation where the code makes those orderings possible. Reuse an existing test or run a focused reproduction against the normal entry point. Describe what was observed and what remains inferred.

For a consequential invariant with hard-to-enumerate event orderings, read [Model checking](references/model-checking.md). Use the model or executable machine already maintained by the repo when it fits. A source-derived chart, a model check, and a runtime reproduction each supply different evidence. State which evidence the PR includes.

When opening or updating a PR is part of the task, put the result under **Behavior change** and link relevant tests or recordings. A browser demo is useful when seeing the result helps a reviewer.
