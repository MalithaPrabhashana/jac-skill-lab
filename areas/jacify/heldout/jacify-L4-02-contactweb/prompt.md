Jacify this repo: convert the contact-web app (a FastAPI + SQLite server in `server/` and a React
client in `client/`, see `README.md`) into a single Jac web app. It should be a proper Jac codebase
that uses Jac's own features in place of the glue code, not a line-by-line translation. When you
are done, no Python, JavaScript or TypeScript source is left in the project.

The Jac project file is already set up (`jac.toml` with `kind = "web-app"`; the npm packages are
installed). There is no network, so no new packages can be installed, the original app cannot be
run here, and no real language model is available (see "The model" below).

## What must keep working

Everything the app does today: sign up, log in and out, add, list, view and remove people, connect
and disconnect two people, the suggestions on a person's page, the shortest chain of introductions
from one person to another, a person's brief, and asking a question. The pages keep the same
paths, placeholders, button labels and messages as the React client.

Hidden tests check the result. They write

```
import ai;
import from store { PersonSummary, PersonView, Suggestion, add_person, list_people, get_person,
                    remove_person, connect, disconnect, suggestions, intro_path }
import from ai { Brief, person_brief, ask, who_knows }
```

so `store.jac` and `ai.jac` are at the project root and keep the public functions of
`server/store.py` and `server/ai.py` with the same names, arguments and results, except that
there is no `user_id` argument: each function works on the data of the user who is logged in.
`PersonSummary`, `PersonView`, `Suggestion` and `Brief` keep their fields. Every function except
`who_knows` is an authenticated endpoint: a caller who is not logged in gets HTTP 401, and one user
can never see, connect, change or remove another user's people. The tests call the functions
directly and over HTTP as different users. Person ids are strings.

A connection has no direction: connecting A to B also connects B to A, and either order
disconnects them. When several chains of introductions are equally short, `intro_path` may return
any one of them.

## The model

The model features must keep the instructions the original sends: "Write a short brief about one
contact.", "Up to three lowercase topics to talk about." for the topics, "Answer a question about
the user's contacts.", and "List the names of the people connected to the contact with this
name." for the `who_knows` tool that `ask` may call. The brief is written from the person's name,
their about text and the names of their connections. `person_brief` returns `None` for an unknown
person (without calling the model) and when the model's answer cannot be turned into a `Brief`;
any other error is still raised.

The original's demo mode becomes two models declared at module level in `ai.jac`, each used by one
feature:

- `brief_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Brief(headline="A demo brief.", topics=["demo", "people"])`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo reply."`.

The hidden tests replace `ai.brief_llm` and `ai.ask_llm` with their own `MockLLM`s, so each
feature must use its model by that name at call time.

## Running it

`main.jac` exports the client `def:pub app`, and the client uses file-based routing in `pages/`.
No top-level code may run when another file imports any module. `jac check .` must report no
errors, `jac build` must succeed, and `jac run main.jac` must serve the app at
http://localhost:8000.
