# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Students sign up and create courses. In each course they upload notes (PDF, text, Markdown, or photos of handwritten notes). The app pulls the concepts out of the notes into a concept map, quizzes the student with spaced repetition, answers questions with a tutor that uses only their notes, and tracks their progress.

## Run it

```sh
OPENAI_API_KEY=... ./run.sh          # or ENV_FILE=/path/to/.env ./run.sh
```

`run.sh` installs the web dependencies, builds the `studygraph` app into `dist/`, and serves it at http://127.0.0.1:8800. Set `NEOJAC` if the `neojac` binary is not on your `PATH`. Set `JAC_STUDYGRAPH_LISTEN` to use another address.

The AI features use OpenAI `gpt-4.1-mini`, configured in `jac.toml`.

## Features

- **Accounts and courses:** sign up, log in and log out. Each user sees only their own courses.
- **Notes:** drag and drop several files at once, or paste text, and watch each one's processing progress.
  - PDFs and images are transcribed by the AI.
  - Concepts are extracted with a name, definition, difficulty and source note.
  - Relations between concepts are found: prerequisite of, part of, related to.
  - Duplicate concepts are merged across notes.
- **Concept map:** a force-laid-out graph you can zoom, pan and drag. Nodes are colored by mastery (red weak, yellow learning, green strong). Clicking a concept shows its definition, links, source notes and mastery. "Suggest links" asks the AI for missing connections.
- **Quiz:** picks 10 due concepts, weakest first, and asks a mix of multiple-choice and short-answer questions written from the notes.
  - The AI grades short answers with a 0–1 score and an explanation.
  - Mastery and the next review date follow a simple spaced repetition rule.
  - You can resume a quiz after a reload, and the results screen lists what to review next.
- **Tutor:** a streaming chat grounded only in the course's notes, citing the notes it used. It says so when the notes don't cover a question, and it keeps history.
- **Progress:**
  - course mastery, study streak, quizzes this week and concepts due;
  - mastery per concept and per course;
  - quizzes per day and average score over 30 days;
  - an AI weekly summary (strong areas, weak areas, what to study next).

Light and dark mode, a mobile layout, empty states, and a loading state plus an error with a retry button for every AI action.

## Layout

| Path | What it holds |
| --- | --- |
| `archwire.jac` | Layers, spaces, the `studygraph` app and every import wire |
| `schema.jac` | Shapes shared by the server and the browser |
| `srv/` | The server: `store` (graph nodes), `courses`, `concepts`, `quiz`, `tutor`, `progress`, and `ai` (all LLM calls) |
| `ui/` | Browser parts: shell, auth, and one module per tab |
| `pages/` | Routes: home, course page with tabs, layout with sign-in |
| `*/impl/` | The bodies of each module's declarations |
