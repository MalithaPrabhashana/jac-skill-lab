Jacify this repo: convert Skillpath, a learning planner, into a single Jac web app. Today it is
three programs (see `README.md`): a FastAPI + SQLAlchemy server in `server/`, a Node + Express
service in TypeScript in `ai-service/` that holds the two model features, and a React + Redux client
in `client/`. It should be a proper Jac codebase that uses Jac's own features in place of the glue
code and the layers, not a translation of each file. When you are done, no Python, JavaScript or
TypeScript source is left in the project.

The Jac project file is already set up (`jac.toml` with `kind = "web-app"`; the npm packages are
installed). There is no network, so no new packages can be installed, the original app cannot be
run here, and no real language model is available (see "The model" below).

## What must keep working

Everything the app does today: sign up, log in and out, add, list, view and remove topics with
their summary, hours and tags, mark a topic learned or not, add study resources, add and remove
prerequisites (refusing loops), the topics a topic needs within a number of steps, the study
order, related topics, the topics ready to learn, the topics with a tag, a study plan, and asking
a question about the learning plan. The pages keep the same paths, placeholders, button labels and
messages as the React client.

Hidden tests check the result. They write

```
import ai;
import from catalog { TopicSummary, TopicView, Resource, add_topic, list_topics, get_topic, remove_topic,
                      set_learned, add_resource, tagged }
import from paths { add_prerequisite, remove_prerequisite, prerequisites, study_order, related, ready }
import from ai { Plan, study_plan, ask, needs_first }
```

so `catalog.jac`, `paths.jac` and `ai.jac` are at the project root, and they keep the public
methods of the server's services with the same names, arguments and results:

- `catalog.jac`: the methods of `TopicService`.
- `paths.jac`: the methods of `PathService` except `needs_first`.
- `ai.jac`: the methods of `AiService`, and `needs_first` from `PathService`.

There is no owner argument: each function works on the data of the user who is logged in. The
results are the DTOs without the `Dto` suffix (`TopicSummaryDto` becomes `TopicSummary`, and so on
for `TopicView`, `Resource` and `Plan`), with the same fields. Every function except `needs_first`
is an authenticated endpoint: a caller who is not logged in gets HTTP 401, and one user can never
see or change another user's topics. The tests call the functions directly and over HTTP as
different users. Topic ids are strings.

## The model

The model features must keep the instructions the original sends: "Plan the study sessions for
learning a topic." for the plan, with `hours` described as "Total hours of study the plan needs.";
"Answer a question about the user's learning plan." for questions; and "List the names of the
topics that must be learned right before a topic." for the `needs_first` tool that `ask` may call.
The model reads the topic's name, summary and hours, and the names of the topics still to learn
before it (its study order without the topic itself). `study_plan` returns `None` for an unknown
topic (without calling the model) and when the model's answer cannot be turned into a `Plan`; any
other error is still raised.

The original's demo mode becomes two models declared at module level in `ai.jac`, each used by one
feature:

- `plan_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Plan(sessions=["Demo session."], hours=3)`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo answer."`.

The hidden tests replace `ai.plan_llm` and `ai.ask_llm` with their own `MockLLM`s, so each feature
must use its model by that name at call time.

## Running it

`main.jac` exports the client `def:pub app`, and the client uses file-based routing in `pages/`.
No top-level code may run when another file imports any module. `jac check .` must report no
errors, `jac build` must succeed, and `jac run main.jac` must serve the app at
http://localhost:8000.
