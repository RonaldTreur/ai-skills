# Architecture checklist

Read this at the architecture step of a review. The web rules belong to [[developing-web-projects]].

## Design red flags

Judge every module touched by the diff as if the next contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. A design is right when a change that looks right from one file is right for the whole repo.

- **Shallow module.** A large interface hiding little complexity. Callers coordinate several methods for one operation; public options expose internal stages; learning the interface does not spare the caller the implementation. Prefer a simple interface backed by substantial behavior. A deep module is not a deep call chain.
- **Information leakage.** One representation, policy or protocol detail appears in more than one module, so changing it needs coordinated edits. Public re-exports of transport or wire types are leakage; parse into domain types behind the interface.
- **Temporal decomposition.** Modules organized by execution order (load, validate, transform, save) instead of by the knowledge they own, repeating one representation and its invariants across stages. Group by domain knowledge and ownership.
- **Pass-through method.** Forwards the same arguments to another method with the same shape. Remove it, or move the responsibility to the module that can finish the operation; keep a forwarding boundary only when it adds policy or adaptation.
- **Split ownership.** More than one module writes the same state or keeps its own copy. Give each piece of state one owner; others read it or ask the owner.
- **Two ways to do one task.** An agent copies whichever it finds first, so every way keeps gaining callers. Keep one; migrate the callers and delete the others in the same change.
- **Importable internals.** A caller can import a module's internals, so the shortest compiling path makes them part of the interface. Make an import from outside fail the build.
- **Contract narrowing.** An override, a new implementation or a changed signature that narrows accepted inputs, changes return guarantees, or alters error behavior that callers branch on. Callers written against the old contract break silently.
- **Hand-synced list.** Two or more places list the same items and adding one means editing every list. Keep one and derive the others, or make the build fail when they disagree.

## Web Components checks (if present)
- Shadow DOM used appropriately.
- Attribute/property behavior is explicit and consistent.
- `observedAttributes` and lifecycle callbacks are used correctly.
- Event listeners are attached/cleaned safely.

## HTML-first quality
- Semantic elements preferred over generic wrappers.
- Accessible forms and labels.
- Proper heading hierarchy.

## Refactor guidance
- Prefer small, low-risk, incremental refactors.
- Avoid broad rewrites unless there is a clear and immediate risk justification.
- Document tradeoffs and migration path when deferring larger cleanup.
