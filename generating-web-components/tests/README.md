# Regression tests for `base-component.ts`

These Playwright tests are the specification for `BaseComponentElement` and its decorators. Each test in `base/` names the behavior it protects.

## Changing the base class

- Build and test the change in a project that has copied `base-component.ts` and can run these tests in Chromium, Firefox and WebKit. This repository has no runner for them.
- Copy the changed file and its new or changed tests back here in one pull request.
- If the change affects generated components, say how in `SKILL.md`.
- A project that copied the file earlier keeps its copy until someone updates it. Each such project records the revision it copied.

## Running the tests in a project

The specs expect:

- `base/base.html` served at `/tests/base/base.html`.
- Each file in `base/elements/` built to an ES module at `/tests/base/dist/<name>.js`. The build must lower standard (2023-11) decorators and the `accessor` keyword, because no browser parses them yet.
- The import of `base-component.js` in each element file pointed at the project's copy.
