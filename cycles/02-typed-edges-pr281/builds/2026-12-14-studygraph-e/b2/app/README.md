# StudyGraph

An AI study companion. Upload lecture notes (PDF, text, or photos of handwritten notes and
whiteboards), and StudyGraph turns them into a concept map, writes quizzes with spaced
repetition, answers questions in a tutor chat grounded in your notes, and tracks your progress.

Built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Run it

1. Put the neojac 0.6.11 binary at `bin/neojac` (it is not committed):
   `gh release download v0.6.11 -R jaseci-labs/neojac` and pick the build for your platform.
2. Have an OpenAI key in the env file. `run.sh` reads only `OPENAI_API_KEY` from
   `~/Work/testing-apps/.env`. Set `STUDYGRAPH_ENV_FILE` to use another
   file, or export `OPENAI_API_KEY` yourself.
3. `./run.sh`, then open http://127.0.0.1:9220/. Set `JAC_WEB_LISTEN` to change the address.

The first run installs the npm and PyPI dependencies listed in `jac.toml` (React, Vite,
cytoscape, pypdf). Data is kept in `.jac/` and survives restarts.

`./bin/neojac check` type-checks the whole project, and `./bin/neojac fmt --fix .` formats it.

## Features

- **Accounts and courses.** Sign up, log in and log out. Each user has any number of courses,
  and every endpoint only reaches the signed-in user's own graph.
- **Notes.** Upload PDF, text, Markdown or image files, or paste text. Processing streams its
  progress: reading (PDF text, or AI transcription for images and scanned PDFs), concept
  extraction, then relations. Concepts that match one already in the course (by normalized name,
  or because the AI maps them to a known name) are merged, keeping every source note.
- **Concept map.** An interactive cytoscape graph colored by mastery (red weak, amber learning,
  green strong, dashed for not yet quizzed). Clicking a concept shows its definition, linked
  concepts, source notes and mastery. "Suggest missing links" asks the AI for new relations,
  which you can add one by one or all at once.
- **Quizzes.** "Start quiz" picks up to 10 due concepts, weakest first. The AI writes a mix of
  multiple-choice and short-answer questions from the notes only. Multiple choice is graded
  locally; short answers are graded by the AI with a score from 0 to 1 and an explanation.
  A quiz in progress survives a reload. The results screen lists what to review next.
- **Spaced repetition.** After each answer with score `s`: mastery moves halfway toward `s`.
  If `s < 0.6` the concept is due again in 10 minutes and its interval resets; if
  `0.6 <= s < 0.85` the interval grows 1.5× (at least 1 day); otherwise it grows 2.5×
  (at least 1 day).
- **Tutor.** A streaming chat per course that answers only from the course's notes and concepts,
  cites notes as `[Note title]` chips, says when the notes don't cover a question, and keeps
  the history.
- **Progress.** Study streak, quizzes this week, course and per-concept mastery, a 30-day
  chart of quizzes (with a table view), and an AI weekly summary of strong areas, weak areas
  and what to study next.

Every AI action has a loading state, and failures show a plain message with a Retry button.
The UI has light and dark modes and a mobile layout with a drawer for the course list.

## Layout

| Path | What it holds |
|---|---|
| `archwire.jac` | Layers, spaces (`api` server, `site` browser, `web` app) and the import wires |
| `model.jac` | Shared view types sent between the server and the page |
| `srv/store.jac` | Graph nodes and edges, ownership checks |
| `srv/ai.jac` | Every LLM function (`by llm`) and its types |
| `srv/notes.jac`, `concepts.jac`, `quiz.jac`, `tutor.jac`, `progress.jac`, `courses.jac` | Endpoints |
| `srv/reader.jac` | PDF and text reading |
| `ui/*.jac`, `pages/*.jac`, `web.jac` | React screens, routes and the app wrapper |
| `styles/site.css` | All styles, light and dark |
| `*/impl/*.impl.jac` | Bodies of the declarations in the module beside them |
