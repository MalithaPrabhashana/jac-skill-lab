# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

## Architecture

```
client (React, :5173)  --/api-->  server (FastAPI, :8001)  --HTTP-->  ai-service (Express, :8002)
                                        ^                                   |
                                        +---- /internal/topics/needs-first -+
                                              (needs_first tool callback)
```

### server/ (Python, FastAPI + SQLAlchemy)

- `app/config.py`: settings from `SKILLPATH_*` environment variables.
- `app/db.py`: engine, session factory, `get_db` (one transaction per request).
- `app/models/`: ORM models: `User`, `Topic`, `Prerequisite` (topic -> the topic it needs first),
  `Tag` and `TopicTag`, `Progress` (a row means the topic is learned), `Resource`.
- `migrations/`: numbered SQL files and `runner.py`, applied on startup (`schema_version` table).
- `app/repositories/`: one repository per table, the only code that builds queries.
- `app/services/`: business rules (`TopicService`; `PathService` for prerequisites, loops, study
  order, related topics and what is ready; `AiService`; `AuthService`).
- `app/schemas/`: Pydantic DTOs for every request and response; `app/mappers/` turns ORM rows into
  DTOs (public ids are strings, rows use integer keys) and builds the AI service payloads.
- `app/security.py`: PBKDF2 password hashes and HS256 JWT access tokens.
- `app/api/`: routers under `/api`; `deps.py` resolves the bearer token to the user and builds the
  services. Every `/api` route except signup and login needs a token (401 otherwise), and every
  query is scoped to the logged-in user. `/internal/topics/needs-first` is only for the AI service
  (shared `X-Internal-Token` plus `X-Owner-Id`).
- `app/clients/ai_client.py`: HTTP client for the AI service. A 422 `output_parse_error` from
  `/v1/plan` becomes "no plan" (`null`); any other failure is a 502.
- `tests/`: pytest tests with FastAPI's `TestClient` and a fake AI client.

### ai-service/ (TypeScript, Node + Express)

- `src/chain/`: a small hand-written chain library: `PromptTemplate` / `ChatPromptTemplate`,
  `StructuredOutputParser` (JSON out of the model's text, typed fields, format instructions),
  `LLMChain` (prompt, model, parser, re-asks the model when the answer does not parse) and
  `ToolCallingAgent` (calls tools the model asks for until it answers in text).
- `src/features/plan.ts`: "Plan the study sessions for learning a topic." with `hours` described as
  "Total hours of study the plan needs."
- `src/features/ask.ts` + `src/tools/needsFirst.ts`: "Answer a question about the user's learning
  plan.", with a `needs_first` tool ("List the names of the topics that must be learned right
  before a topic.") that calls back into the Python server for the user's topics.
- `src/llm/`: an OpenAI chat-completions client, and demo mode: with no `OPENAI_API_KEY` each
  feature gets a `DemoChatModel` that always answers `{"sessions": ["Demo session."], "hours": 3}`
  (plan) or `A demo answer.` (ask).
- `test/`: `node:test` tests for the chain and the HTTP routes in demo mode.

### client/ (React + TypeScript + Redux Toolkit)

- `src/api/`: axios instance (`http.ts`) that adds the bearer token and logs out on a 401, and one
  module per resource.
- `src/auth/`: token storage in `localStorage`, `RequireAuth` route guard.
- `src/store/`: Redux Toolkit slices and thunks (`auth`, `topics`, `topic`, `tag`, `ready`, `ask`).
- `src/pages/` and `src/components/`: `/login`, `/topics`, `/topics/:id`, `/tags/:tag`, `/ready`.

## Running

```
cd server && pip install -r requirements.txt && uvicorn app.main:app --port 8001
cd ai-service && npm install && npm run build && npm start      # demo mode without OPENAI_API_KEY
cd client && npm install && npm run dev                          # http://localhost:5173
```

Tests: `cd server && pytest`, `cd ai-service && npm test`, `cd client && npm run typecheck`.
