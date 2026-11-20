Build Pronet, a professional-network web app in Jac. Each user signs up, logs in and keeps their own
network: people with their skills and jobs, connections between those people, posts that show up in
a feed, and job openings. The app suggests people to connect with, and a language model rates how
well a person fits a job and answers questions about the network.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed, and no real language
model is available (see "The model" below).

## Server contract

Hidden tests write

```
import ai;
import from store { Person, Knows, Company, WorksAt, PersonSummary, PersonView, add_person, list_people,
                    get_person, remove_person, connect, disconnect, set_job, colleagues, suggestions,
                    degree }
import from feed { Post, Wrote, PostView, add_post, feed }
import from openings { Job, JobSummary, JobView, add_job, list_jobs, get_job }
import from ai { Fit, job_fit, ask, search_people }
```

call the functions directly, and also call them over HTTP as different logged-in users. `store.jac`,
`feed.jac`, `openings.jac` and `ai.jac` are at the project root.

Every function below except `search_people` is an authenticated endpoint: a caller who is not logged
in gets HTTP 401, and each logged-in user works only on their own `root`, so one user can never see
or change another user's network. "Sorted by name" always means ignoring case.

`store.jac`, the people and how they are connected:

- `node Person` with fields `name: str`, `headline: str` and `skills: list[str]`, attached to the
  user's `root`.
- `edge Knows` from a `Person` to a `Person`: a connection between two people. A connection is
  stored as one edge but counts both ways: if A is connected to B, B is connected to A.
- `node Company` with field `name: str`, attached to the user's `root`.
- `edge WorksAt` from a `Person` to a `Company` with field `title: str`, the job title.
- `obj PersonSummary` with fields `id: str` (the person's `jid`) and `name: str`.
- `obj PersonView` with fields `id: str`, `name: str`, `headline: str`, `skills: list[str]`,
  `company: str` and `title: str` (both `""` when the person has no job), and
  `connections: list[PersonSummary]` sorted by name.
- `add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None`: name and headline
  are trimmed; each skill is trimmed and lowercased, empty skills are dropped and repeats are
  dropped, keeping the first. Returns `None`, and adds nothing, if the name is then empty or the user
  already has a person with that name ignoring case.
- `list_people() -> list[PersonSummary]`: sorted by name.
- `get_person(person_id: str) -> PersonView | None`: `None` if the user has no person with that id.
- `remove_person(person_id: str) -> bool`: removes the person with their connections, their job
  and their posts (the company stays). `False` if the user has no person with that id.
- `connect(a_id: str, b_id: str) -> bool`: connects two people with one `Knows` edge from the first
  to the second and returns `True`. Returns `False`, and adds nothing, if either person is not the
  user's, the ids are the same, or the two are already connected in either direction.
- `disconnect(a_id: str, b_id: str) -> bool`: removes the connection between the two, whichever way
  its edge points; `False` if they are not connected.
- `set_job(person_id: str, company: str, title: str) -> bool`: company and title are trimmed. Links
  the person with a `WorksAt` edge to the user's `Company` with that name ignoring case, creating the
  company if there is none, and replaces any job the person had. `False`, changing nothing, for an
  unknown person or an empty company name.
- `colleagues(person_id: str) -> list[str]`: the names of the other people who work at the same
  company, sorted by name. `[]` for an unknown person or one with no job.
- `suggestions(person_id: str) -> list[str]`: people to connect with: the names of everyone exactly
  two connections away (connected to one of this person's connections, but not to this person, and
  not the person), most mutual connections first, ties sorted by name. `[]` for an unknown person.
- `degree(a_id: str, b_id: str) -> int`: the fewest connections from the first person to the
  second: `0` for the same person, `1` for a direct connection. `-1` if there is no path or either
  person is unknown.

`feed.jac`, posts and the feed:

- `node Post` with field `text: str`, and `edge Wrote` from the `Person` who wrote it to the `Post`.
- `obj PostView` with fields `author: str` (the writer's name) and `text: str`.
- `add_post(person_id: str, text: str) -> bool`: the text is trimmed. `False`, adding nothing, for an
  unknown person or an empty text.
- `feed(person_id: str) -> list[PostView]`: the posts written by this person's connections (not by
  the person), newest first: the post added last comes first. `[]` for an unknown person.

`openings.jac`, job openings:

- `node Job` with fields `title: str`, `company: str` and `description: str`, attached to the user's
  `root`.
- `obj JobSummary` with fields `id: str` and `title: str`; `obj JobView` with fields `id: str`,
  `title: str`, `company: str` and `description: str`.
- `add_job(title: str, company: str, description: str) -> JobSummary | None`: all three trimmed;
  `None`, adding nothing, if the title or company is then empty.
- `list_jobs() -> list[JobSummary]`: sorted by title ignoring case.
- `get_job(job_id: str) -> JobView | None`: `None` if the user has no job with that id.

`ai.jac`, the two model-backed features:

- `obj Fit` with fields `score: int` and `reasons: list[str]`. The model must be told what `score`
  is: "From 0 to 100, how well the person fits the job."
- `job_fit(job_id: str, person_id: str) -> Fit | None`: has the model read the job's title, company
  and description and the person's name, headline and skills, and return a `Fit`. The model must be
  told what it does: "Rate how well a person fits a job." Returns `None` for an unknown job or
  person (without calling the model) and when the model's answer cannot be converted into a `Fit`.
  Any other error must still be raised.
- `search_people(skill: str) -> list[str]`: not an endpoint. The names of the user's people who have
  that skill, ignoring case, sorted by name. The model must be told what it does: "Find the names of
  the people in the user's network who have a skill."
- `ask(question: str) -> str`: the model answers the question and may call `search_people` as a tool
  while it does. The model must be told what it does: "Answer a question about the user's network."

## The model

No real model is available. `ai.jac` declares two models at module level, each used by one feature:

- `fit_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Fit(score=80, reasons=["Demo reason."])`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo answer."`.

The hidden tests replace `ai.fit_llm` and `ai.ask_llm` with their own `MockLLM`s, so each feature
must use its model by that name at call time.

## Pages

`main.jac` imports the server API and exports the client `def:pub app`. The client uses file-based
routing in `pages/`.

- `/login`: a text input with placeholder `Username`, a password input with placeholder
  `Password`, and two buttons, `Log in` and `Sign up`. `Sign up` creates the account with that
  username and password, logs in, and goes to `/people`. `Log in` logs in and goes to `/people`; if
  the login fails it stays and shows the text `Login failed`.
- `/people`, `/people/<id>`, `/jobs` and `/jobs/<id>` need a logged-in user: a visitor who is not
  logged in is sent to `/login`. `/` sends the visitor on to `/people`.
- Every page while a user is logged in shows a link `People` to `/people`, a link `Jobs` to `/jobs`
  and a `Log out` button that logs out and goes to `/login`.
- `/people`: a form with inputs with placeholders `Name`, `Headline` and `Skills` (skills typed
  separated by commas) and a submit button `Add person`. When `add_person` returns `None` the page
  shows `Could not add person`; otherwise the fields clear and the list refreshes without a page
  reload. Each person is shown as a link to `/people/<id>` whose text is exactly their name. Below,
  a form with an input with placeholder `Question` and a submit button `Ask` shows the model's
  answer.
- `/people/<id>`: a link `All people` back to `/people`; the person's name and headline; the text
  `Skills: ` followed by the skills joined with `, ` (or `Skills: none`); the text `Works at: `
  followed by `<title> at <company>` (or `Works at: none`); under `Connections`, each connection as
  a link to their page whose text is exactly their name; and the text `Suggested: ` followed by the
  names from `suggestions` joined with `, ` (or `Suggested: none`).
  - A form with an input with placeholder `Connect with` and a submit button `Connect` connects this
    person to the user's person with that name, ignoring case, and refreshes the connections,
    suggestions and feed. If there is no such person it shows `No such person`.
  - A form with inputs with placeholders `Company` and `Job title` and a submit button `Save job`
    calls `set_job` and refreshes `Works at:`.
  - A form with an input with placeholder `Write a post` and a submit button `Post` adds a post
    written by this person.
  - Under `Feed`, each post from `feed` as the text `<author>: <text>`.
  - A button `Remove person` removes the person and goes to `/people`.
- `/jobs`: a form with inputs with placeholders `Title`, `Company` and `Description` and a submit
  button `Add job`; when `add_job` returns `None` the page shows `Could not add job`, otherwise the
  fields clear and the list refreshes. Each job is shown as a link to `/jobs/<id>` whose text is
  exactly its title.
- `/jobs/<id>`: a link `All jobs`; the job's title, company and description; a form with an input
  with placeholder `Candidate` and a submit button `Check fit` that rates the user's person with
  that name, ignoring case, for this job and shows the text `Score: ` followed by the score, and
  each reason. If there is no such person it shows `No such person`.

No top-level code may run when another file imports any of these modules.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
