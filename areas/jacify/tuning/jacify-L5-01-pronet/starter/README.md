# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

## Architecture

```
client (React, :5173)  --/api-->  server (FastAPI, :8001)  --HTTP-->  ai-service (Express, :8002)
                                        ^                                   |
                                        +---- /internal/people/search ------+
                                              (search_people tool callback)
```

### server/ (Python, FastAPI + SQLAlchemy)

- `app/config.py`: settings from `PRONET_*` environment variables.
- `app/db.py`: engine, session factory, `get_db` (one transaction per request).
- `app/models/`: ORM models: `User`, `Person` (skills stored as CSV), `Connection` (one row per
  connection, counted both ways), `Company`, `Employment` (a person's current job), `Post`, `Job`.
- `migrations/`: numbered SQL files and `runner.py`, applied on startup (`schema_version` table).
- `app/repositories/`: one repository per table, the only code that builds queries.
- `app/services/`: business rules (`PersonService`, `NetworkService` for colleagues, suggestions
  and degrees, `FeedService`, `JobService`, `AiService`, `AuthService`).
- `app/schemas/`: Pydantic DTOs for every request and response; `app/mappers/` turns ORM rows into
  DTOs (public ids are strings, rows use integer keys).
- `app/security.py`: PBKDF2 password hashes and HS256 JWT access tokens.
- `app/api/`: routers under `/api`; `deps.py` resolves the bearer token to the user and builds the
  services. Every `/api` route except signup and login needs a token (401 otherwise), and every
  query is scoped to the logged-in user. `/internal/people/search` is only for the AI service
  (shared `X-Internal-Token` plus `X-Owner-Id`).
- `app/clients/ai_client.py`: HTTP client for the AI service. A 422 `output_parse_error` from
  `/v1/fit` becomes "no fit" (`null`); any other failure is a 502.
- `tests/`: pytest smoke tests with FastAPI's `TestClient` and a fake AI client.

### ai-service/ (TypeScript, Node + Express)

- `src/chain/`: a small hand-written chain library: `PromptTemplate` / `ChatPromptTemplate`,
  `StructuredOutputParser` (JSON out of the model's text, typed fields, format instructions),
  `LLMChain` (prompt, model, parser, re-asks the model when the answer does not parse) and
  `ToolCallingAgent` (calls tools the model asks for until it answers in text).
- `src/features/fit.ts`: "Rate how well a person fits a job." with `score` described as "From 0 to
  100, how well the person fits the job."
- `src/features/ask.ts` + `src/tools/searchPeople.ts`: "Answer a question about the user's
  network.", with a `search_people` tool ("Find the names of the people in the user's network who
  have a skill.") that calls back into the Python server for the user's people.
- `src/llm/`: an OpenAI chat-completions client, and demo mode: with no `OPENAI_API_KEY` each
  feature gets a `DemoChatModel` that always answers `{"score": 80, "reasons": ["Demo reason."]}`
  (fit) or `A demo answer.` (ask).
- `test/`: `node:test` tests for the chain and the HTTP routes in demo mode.

### client/ (React + TypeScript + Redux Toolkit)

- `src/api/`: axios instance (`http.ts`) that adds the bearer token and logs out on a 401, and one
  module per resource.
- `src/auth/`: token storage in `localStorage`, `RequireAuth` route guard.
- `src/store/`: Redux Toolkit slices and thunks (`auth`, `people`, `person`, `jobs`, `job`, `ask`).
- `src/pages/` and `src/components/`: `/login`, `/people`, `/people/:id`, `/jobs`, `/jobs/:id`.

## Running

```
cd server && pip install -r requirements.txt && uvicorn app.main:app --port 8001
cd ai-service && npm install && npm run build && npm start      # demo mode without OPENAI_API_KEY
cd client && npm install && npm run dev                          # http://localhost:5173
```

Tests: `cd server && pytest`, `cd ai-service && npm test`, `cd client && npm run typecheck`.
