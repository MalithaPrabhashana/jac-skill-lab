# Contact web

Users sign up and keep a private list of the people they know, and record who among them knows
whom. Each person's page lists their connections, suggests people they might want to meet (ranked
by how many connections they share), and finds the shortest chain of introductions to someone
else. A language model writes a short brief about a person and answers questions about the
network.

- `server/`: FastAPI + SQLite. `db.py` schema, `auth.py` accounts and session tokens, `store.py`
  people and connections, `ai.py` the two model features, `llm.py` a chat-completions client
  (demo mode with canned answers when `OPENAI_API_KEY` is unset), `main.py` the HTTP routes.
- `client/`: React + Vite + react-router. `src/api.ts` wraps every HTTP call; `src/pages/` holds
  the login, people and person pages.

Run: `cd server && pip install -r requirements.txt && uvicorn main:app --port 8001`, then
`cd client && npm install && npm run dev`.
