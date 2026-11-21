---
name: jac-jacify
description: Load first when asked to convert ("jacify") an existing Python, JavaScript or TypeScript repo into Jac. Maps each kind of glue code (SQL, auth and tokens, REST routes and fetch, prompt strings and JSON parsing, React state and routing) to the Jac feature that replaces it, names the skill to load for the detail, and gives the order to work in.
---

# Jacify a polyglot repo (jac 0.39)

No docs or examples are installed; do not search jac's install folder. This is the map; the
detail is in the skills named in the last column. Load each one when you reach that part.

## What replaces what

| In the original | In Jac | Skill |
|---|---|---|
| Tables, ORM models, `user_id` columns | `node`s attached to the user's `root`; each user has their own root, so the `user_id` argument disappears | jac-graph |
| Join or link tables, foreign keys | `edge X: A --> B {}`; `del n;` removes a node and every edge on it, so cascades need no code | jac-graph |
| Loops and BFS over link tables | an edge query `[n ->:X:->]` or a walker; ids are `jid(n)` strings | jac-graph |
| Users table, password hashing, tokens, `current_user` | delete it all: `def:protect` gives 401 to callers not logged in; the client uses `jacSignup`, `jacLogin`, `jacLogout`, `jacIsLoggedIn` | jac-webapp-auth-pages |
| REST routes, `api.ts`, `fetch`, `localStorage` token | delete it all: pages import the server functions and `await` them | jac-webapp |
| Pydantic or dataclass models | `obj`; a field description becomes `sem Obj.field = "...";` | jac-byllm |
| Prompt strings, JSON schema, `json.loads`, tool-calling loop | `def f(...) -> Type by llm(tools=[g]);` plus `sem f = "<the original instruction>";`; a bad answer raises `OutputConversionError` | jac-byllm |
| Demo mode with canned answers | a `glob` `MockLLM` declared below the types | jac-byllm |
| React `useState`, `useEffect`, react-router | `has` fields, `can with [dep] entry`, files in `pages/` | jac-webapp, jac-webapp-auth-pages |
| Many server files | one `.jac` module per concern, imported by name | jac-multifile |

Keep the original's public function names, arguments (minus `user_id`) and results, and copy
its instruction strings word for word into `sem`.

## Order

1. Read the whole original once and list its public functions, its data, its pages and its
   model calls. Do not run it; write down the behaviour instead.
2. Server first: types and data, then the functions, then the model features. `jac check .`
3. Pages, keeping every path, placeholder, button label and message. `jac build`.
4. Delete the original sources (`server/`, `client/`, `requirements.txt`, `package.json` of the
   old client) so no Python, JavaScript or TypeScript is left. `jac check .` and `jac build` again.
5. Check once in the browser: one pass through each page as two users. Do not re-test each
   page after every small edit; fix, rebuild, then repeat the pass.

## Plain Jac the original's code will need

```jac
try {
    x = risky();
} except ValueError as e {
    x = None;
}

with entry:__main__ {      # never in a module the app imports
    print(jid(made));
}
```

Testing as logged-in users (only if you write your own tests):

```jac
import tempfile;
import from jaclang.testing.testing { JacTestClient }

test "endpoints need a login" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    assert client.post("/function/list_notes", json={}).status_code == 401;
    client.register_user("alice", "pass-word-123");
    resp = client.post("/function/list_notes", json={});
    assert resp.json()["data"]["result"] == [];
    client.close();
}
```

`client.login(user, password)` switches back to an existing user.
