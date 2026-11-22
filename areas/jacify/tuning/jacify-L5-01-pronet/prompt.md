Jacify this repo: convert Pronet, a professional-network app, into a single Jac web app. Today it
is three programs (see `README.md`): a FastAPI + SQLAlchemy server in `server/`, a Node + Express
service in TypeScript in `ai-service/` that holds the two model features, and a React + Redux client
in `client/`. It should be a proper Jac codebase that uses Jac's own features in place of the glue
code and the layers, not a translation of each file. When you are done, no Python, JavaScript or
TypeScript source is left in the project.

The Jac project file is already set up (`jac.toml` with `kind = "web-app"`; the npm packages are
installed). There is no network, so no new packages can be installed, the original app cannot be
run here, and no real language model is available (see "The model" below).

## What must keep working

Everything the app does today: sign up, log in and out, add, list, view and remove people with
their headline and skills, connect and disconnect people, set a person's job, colleagues, people
to connect with, degrees of separation, posts and the feed, job openings, a job fit rating, and
asking a question about the network. The pages keep the same paths, placeholders, button labels
and messages as the React client.

Hidden tests check the result. They write

```
import ai;
import from store { PersonSummary, PersonView, add_person, list_people, get_person, remove_person,
                    connect, disconnect, set_job, colleagues, suggestions, degree }
import from feed { PostView, add_post, feed }
import from openings { JobSummary, JobView, add_job, list_jobs, get_job }
import from ai { Fit, job_fit, ask, search_people }
```

so `store.jac`, `feed.jac`, `openings.jac` and `ai.jac` are at the project root, and they keep the
public methods of the server's services with the same names, arguments and results:

- `store.jac`: the methods of `PersonService` and `NetworkService` except `search_people`.
- `feed.jac`: the methods of `FeedService`.
- `openings.jac`: the methods of `JobService`.
- `ai.jac`: the methods of `AiService`, and `search_people` from `NetworkService`.

There is no owner argument: each function works on the data of the user who is logged in. The
results are the DTOs without the `Dto` suffix (`PersonSummaryDto` becomes `PersonSummary`, and so
on for `PersonView`, `PostView`, `JobSummary`, `JobView` and `Fit`), with the same fields. Every
function except `search_people` is an authenticated endpoint: a caller who is not logged in gets
HTTP 401, and one user can never see or change another user's network. The tests call the
functions directly and over HTTP as different users. Person and job ids are strings.

## The model

The model features must keep the instructions the original sends: "Rate how well a person fits a
job." for the fit, with `score` described as "From 0 to 100, how well the person fits the job.";
"Answer a question about the user's network." for questions; and "Find the names of the people in
the user's network who have a skill." for the `search_people` tool that `ask` may call. The model
reads the job's title, company and description and the person's name, headline and skills.
`job_fit` returns `None` for an unknown job or person (without calling the model) and when the
model's answer cannot be turned into a `Fit`; any other error is still raised.

The original's demo mode becomes two models declared at module level in `ai.jac`, each used by one
feature:

- `fit_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Fit(score=80, reasons=["Demo reason."])`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo answer."`.

The hidden tests replace `ai.fit_llm` and `ai.ask_llm` with their own `MockLLM`s, so each feature
must use its model by that name at call time.

## Running it

`main.jac` exports the client `def:pub app`, and the client uses file-based routing in `pages/`.
No top-level code may run when another file imports any module. `jac check .` must report no
errors, `jac build` must succeed, and `jac run main.jac` must serve the app at
http://localhost:8000.
