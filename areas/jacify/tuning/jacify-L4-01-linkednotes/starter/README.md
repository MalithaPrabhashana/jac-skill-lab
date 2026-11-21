# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

- `server/`: FastAPI + SQLite. `db.py` schema, `auth.py` accounts and bearer tokens, `store.py`
  notes and links, `ai.py` the two model features, `llm.py` a chat-completions client (demo mode
  with canned answers when `OPENAI_API_KEY` is unset), `main.py` the HTTP routes.
- `client/`: React + Vite + react-router. `src/api.ts` wraps every HTTP call; `src/pages/` holds
  the login, notes and note pages.

Run: `cd server && uvicorn main:app --port 8001`, then `cd client && npm run dev`.
