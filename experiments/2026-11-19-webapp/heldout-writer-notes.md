# Held-out writer notes, 2026-11-19 webapp

Three tasks written (one each L1, L2, L3), all validated in the container (reference passes, empty
starter and every wrong solution fail). Do not read this file before the final batch.

## Grader traps (for whoever writes web-app graders next)

- `grader_tests.jac` is copied into the project before `jac build`, and `jac build` seals every `.jac`
  file in the folder. A grader that does not compile cleanly (for example a bare `-> list` return
  type, E1036) fails the build, so the reference "fails" with run_ok=false and 0 tests. Type every
  helper fully (`list[Item]`, not `list`).
- The checker narrows strictly: `x = f(); x.id` where `f` returns `T | None` is E1099 even right after
  an `assert x is not None`. In graders, wrap such calls in a helper that raises when the value is
  None and returns `T`.
- `jac browse get value <sel>` does not exist ("unknown get target: value"), and a check built on it
  passes vacuously when its output is filtered. Read input values with
  `jac browse eval "document.querySelector(...).value"`. Prove every UI check with a wrong solution
  that should fail it.
- `jac browse eval "location.pathname"` works for route checks (strip quotes and whitespace).
- `JacTestClient` in the grading container: `resp.json()["data"]["result"]` for `/function/<name>`;
  an anonymous call to a `def:protect` endpoint gives status 401. `jobj(id)` on another user's node
  returns nothing usable (access is enforced), so a `jobj` lookup is not a cross-user leak.

## jac 0.39.2 behaviour seen while writing references

- A walker ability named `list` (`can list with Root entry`) shadows the builtin `list` inside the
  walker, so `has reports: list[Item]` becomes Unknown and the client gets E1001 "Cannot assign
  <Unknown> to list[Item]" at `result.reports`. The error points at the client, not the walker.
- A server module whose name matches a folder under `pages/` (server `decks.jac` with
  `pages/(auth)/decks/`) makes `import from decks { ... }` inside that page folder resolve to the
  folder: E5084 "resolves to no client-reachable module" plus W1101 on every name. Renaming the
  server module fixed it. Worth checking whether this is a jac bug (resolver prefers the sibling
  directory over the project-root module).
- `import from <module>` (no dot) from `pages/` and `pages/(auth)/x/` resolves a project-root module
  fine otherwise.
- `jacSignup` with a bare username (no `@`) works under the default auth policy in the container.
