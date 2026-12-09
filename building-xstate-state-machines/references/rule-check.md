# Rule check

Read this when a machine carries rules the product or security side must be able to judge, and before changing a machine that already has a rule check. The deliverable is a chart in the reader's words with each rule-breaking state marked and the shortest path to it, produced by a test that runs in the project's own test runner.

## Recipe

1. **Write the rules as sentences the reader agreed to.** "No data leaves before the user has agreed." "Every error state has a way out." "The detail view always has a selection." Each becomes a predicate over the snapshot that returns the broken promise or `null`.
2. **Stub every invoked actor and feed its outcomes as events.** The walk never runs actors. Add `{ type: 'xstate.done.actor.<id>', output }` and `{ type: 'xstate.error.actor.<id>', error }` to the event sample so success and failure paths are explored.
3. **Give one concrete sample per event type.** The walk explores every order of the samples, so one value each is enough to reach every state; add a second value only when a guard branches on it.
4. **Project context to what the reader can see.** `serializeState` returns the state value plus the handful of context facts a rule or a label depends on (loaded or not, which panel is open, which item is selected). Without this projection the walk explodes on context values.
5. **Walk and check.** `getShortestPaths` from `@xstate/graph` (3.x for XState 5) returns one path per reachable projected state, the first being the shortest; apply every rule to every path end. `getAdjacencyMap` gives out-degrees for the "way out" rule.
6. **Name steps and states in the reader's words.** A map from event type to "you go back" or "the fetch fails", and from state value to "Overview with data". The path to a break reads as "the fetch fails, then you open the detail view, then you go back".
7. **Draw the chart from the adjacency map.** Project to the state value, one edge per distinct (from, to, label), `stateDiagram-v2` in Mermaid, a `breaks` class on every state where a rule fails. Keep it under about twenty arrows; coarsen labels before hiding steps.
8. **Fail the test on any break** and print the paths. A break is a finding about the machine or about the rule; decide which before touching either, and never weaken a rule to make it pass.

## Skeleton

```ts
const RULES: Record<string, (s: Snapshot) => string | null> = {
	'Ready view has data': (s) => (s.matches({ overview: 'ready' }) && s.context.window === null ? 'ready without data' : null),
};
const view = (s: Snapshot) => JSON.stringify({ at: stateKey(s), loaded: s.context.window !== null, panel: s.context.selected });
const paths = getShortestPaths(machine, { events: EVENTS, serializeState: view, input: {} });
for (const [name, rule] of Object.entries(RULES))
	for (const path of paths) {
		const broken = rule(path.state);
		if (broken) findings.push(`${name}: ${broken}. Path: ${path.steps.map((st) => STEP_LABEL[st.event.type]).join(', then ')}`);
	}
```

## What it found on first use

On a four-state machine of 170 lines, five rules ran in under a second and three broke: a back transition that targeted a loaded state unconditionally, so opening the detail view during loading and going back reached "ready" with no data; an error message cleared only on success, so it survived into three other states; and, as a consequence of the first, a brush that could exist without data. None of the existing unit tests reached those paths.
