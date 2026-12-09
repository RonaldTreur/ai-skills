# Rule check

Read this when writing a rule check for a machine, and before changing a machine that already has one.

## Recipe

1. **Write the rules as sentences for the reader to confirm.** "No data leaves before the user has agreed." "Every error state has a way out." "The detail view always has a selection." Each becomes a predicate over the snapshot that returns the broken promise or `null`.
2. **Feed actor outcomes as events.** The walk never runs invoked actors. Give each invoke an explicit `id` and add `{ type: 'xstate.done.actor.<id>', output }` and `{ type: 'xstate.error.actor.<id>', error }` to the event sample, so success and failure paths are explored.
3. **Give one concrete sample per event type**, and a second value wherever a guard branches on the payload. A caller-supplied sample replaces the machine's own event list, so every sample is tried in every state.
4. **Project the snapshot with `serializeState`.** The walk keeps one snapshot per projected key and explores only from that one. The projection must therefore include the state value, every context fact a rule or a label depends on, and every fact a guard reads (a retry counter, a flag). Leaving out a fact a guard reads hides reachable states and the check passes falsely. Leaving in facts nothing reads makes the walk explode.
5. **Walk and check.** `getShortestPaths` from `@xstate/graph` (3.x for XState 5) returns one path per reachable projected state, each the shortest to that state. Apply every rule to every path's end state.
6. **Check "a way out" from the adjacency map.** In `getAdjacencyMap`, every entry lists a transition for every sample, most of them self-loops. A state has a way out only when at least one transition's projected target differs from the source.
7. **Name steps and states in the reader's words.** A map from event type to "you go back" or "the fetch fails", and from state value to "Overview with data". Every path begins with an `xstate.init` step; drop it. A path then reads "the fetch fails, then you open the detail view, then you go back".
8. **Draw the chart from the adjacency map.** Project to the state value, one edge per distinct (from, to, label), skip self-loops, `stateDiagram-v2` in Mermaid, a `breaks` class on every state where a rule fails. Keep it under about twenty arrows; coarsen labels before hiding steps.
9. **Fail the test on any break** and print the paths. A break is a finding about the machine or about the rule; decide which before touching either, and never weaken a rule to make it pass.

## Skeleton

```ts
import { getAdjacencyMap, getShortestPaths } from '@xstate/graph';
import type { SnapshotFrom } from 'xstate';

type Snap = SnapshotFrom<typeof machine>;

const RULES: Record<string, (s: Snap) => string | null> = {
	'Ready view has data': (s) => (s.matches({ overview: 'ready' }) && s.context.window === null ? 'ready without data' : null),
};
const view = (s: Snap) => JSON.stringify({ at: s.value, loaded: s.context.window !== null, retries: s.context.retries });

// Actor outcome events are not in the machine's event union, and `input` must satisfy the
// machine's input type, so the options object needs a cast.
const options = { events: EVENTS, serializeState: view, input: INPUT } as never;
const paths = getShortestPaths(machine, options);
const adjacency = getAdjacencyMap(machine, options);

const findings: string[] = [];
for (const [name, rule] of Object.entries(RULES))
	for (const path of paths) {
		const broken = rule(path.state as Snap);
		if (!broken) continue;
		const steps = path.steps.filter((st) => (st.event.type as string) !== 'xstate.init').map((st) => STEP_LABEL[st.event.type]);
		findings.push(`${name}: ${broken}. Path: ${steps.join(', then ') || 'at the start'}`);
	}

const hasWayOut = (key: string) =>
	Object.values(adjacency[key as never].transitions).some((t) => view(t.state as Snap) !== key);
```
