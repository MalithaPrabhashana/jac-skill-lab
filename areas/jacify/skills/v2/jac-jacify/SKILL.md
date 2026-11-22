---
name: jac-jacify
description: Load first when asked to convert ("jacify") an existing Python, JavaScript or TypeScript repo into Jac. Maps each kind of glue code and layer (SQL and ORM, repositories, services, DTO mappers, auth and tokens, REST routes and fetch, a separate AI service, prompt strings and JSON parsing, React or Redux state and routing) to the Jac feature that replaces it, names the skill to load for the detail, and gives the order to work in.
---

# Jacify a polyglot repo (jac 0.39)

No docs or examples are installed; do not search jac's install folder. This is the map; the
detail is in the skills named in the last column. Load each one when you reach that part.

## What replaces what

| In the original | In Jac | Skill |
|---|---|---|
| Tables, ORM models, `user_id` columns | `node`s attached to the user's `root`; each user has their own root, so the `user_id` argument disappears | jac-graph |
| Join or link tables, foreign keys | `edge X: A --> B {}`; `del n;` removes the node and its edges, but not the nodes it points to | jac-graph |
| Repositories, services, DTOs and mappers | delete the layers: the endpoint functions work on the nodes directly and return `obj`s | jac-graph |
| Loops and BFS over link tables | an edge query `[n ->:X:->]` or a walker; ids are `jid(n)` strings | jac-graph |
| Users table, password hashing, tokens, `current_user` | delete it all: `def:protect` gives 401 to callers not logged in; the client uses `jacSignup`, `jacLogin`, `jacLogout`, `jacIsLoggedIn` | jac-webapp-auth-pages |
| REST routes, `api.ts`, axios, `fetch`, `localStorage` token, a separate AI service called over HTTP | delete it all: pages import the server functions and `await` them; the model features become functions in the same app | jac-webapp |
| Pydantic or dataclass models | `obj`; a field description becomes `sem Obj.field = "...";` | jac-byllm |
| Prompt templates, output parsers, retries, JSON schema, `json.loads`, tool-calling loop | `def f(...) -> Type by llm(tools=[g]);` plus `sem f = "<the original instruction>";`; byLLM retries, and a bad answer raises `OutputConversionError`. A tool is a plain `def`, never `def:pub` | jac-byllm |
| Demo mode with canned answers | a `glob` `MockLLM` declared below the types | jac-byllm |
| React `useState`, `useEffect`, Redux slices and thunks, react-router | `has` fields, `can with [dep] entry`, files in `pages/` | jac-webapp, jac-webapp-auth-pages |
| Many server files | one `.jac` module per concern, imported by name | jac-multifile |

Keep the original's public function names, arguments (minus `user_id`) and results, and copy
its instruction strings word for word into `sem`.

## Before you delete a layer, take its behaviour

Layers disappear; what they do must not. Read each one for rules, and write every rule into the
Jac function that replaces it:

- Migrations and models: `ON DELETE CASCADE` (deleting a parent removes its children: delete the
  child nodes yourself, then the parent), unique and case-insensitive keys (`name_key =
  name.lower()`), defaults.
- Repositories: filters, ordering, case-insensitive lookups, "get or create".
- Services and mappers: trimming, de-duplication, sorting, what is returned on a miss
  (`None`, `False`, `[]`).

## Order

1. Read the original in bulk, one shell command per layer, not one file at a time:
   `for f in server/app/services/*.py; do echo "== $f"; cat "$f"; done`. Read every layer,
   including migrations, repositories and mappers, and list the public functions, the data,
   the rules above, the pages and the model calls. Do not run it.
2. Server first: types and data, then the functions, then the model features. `jac check .`
3. Pages, keeping every path, placeholder, button label and message. `jac build`.
4. Delete the original sources (every server, service and client folder, `requirements.txt`,
   the old `package.json` files) so no Python, JavaScript or TypeScript is left. `jac check .` and `jac build` again.
5. Check once in the browser: one pass through each page as two users. Do not re-test each
   page after every small edit; fix, rebuild, then repeat the pass.

## Plain Jac the original's code will need

```jac
try {
    x = risky();
} except ValueError as e {
    x = None;
}
```

Testing as logged-in users (only if you write your own tests):

```jac
import tempfile;
import from jaclang.testing.testing { JacTestClient }

test "endpoints need a login" {   # my_endpoint: one of your def:protect functions
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    assert client.post("/function/my_endpoint", json={}).status_code == 401;
    client.register_user("alice", "pass-word-123");
    resp = client.post("/function/my_endpoint", json={});
    assert resp.json()["data"]["result"] == [];
    client.close();
}
```

`client.login(user, password)` switches back to an existing user.
