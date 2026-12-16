# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Upload your notes and StudyGraph turns them into a concept map, quizzes you on your weak
spots with spaced repetition, answers questions from your own notes, and tracks your progress.

## Features

- **Accounts and courses**: sign up, log in and out. Each user has their own courses, and
  each course has its own notes, concepts, quizzes, chat and summary.
- **Notes**: upload PDFs, plain text or Markdown, and photos of handwritten notes or a
  whiteboard (PNG, JPEG, WebP, GIF, up to 20 MB), or paste text. Processing shows live
  progress: reading (the AI transcribes PDFs and images), extracting concepts, merging
  duplicates across notes, and linking.
- **Concept map**: an interactive graph you can drag, pan, zoom and search. Concepts are
  coloured by mastery (red weak, yellow learning, green strong). Click a concept to see its
  definition, linked concepts, source notes and mastery. The AI can suggest missing links,
  which you add or dismiss.
- **Quizzes**: picks up to 10 due concepts, weakest first. The AI writes multiple-choice and
  short-answer questions from your notes only and grades short answers with an explanation
  and a 0–1 score. Mastery and the next review date update through spaced repetition.
- **Tutor**: a chat for each course. Answers stream in, come only from your notes, and cite
  the notes they used. When your notes don't cover a question, the tutor says so. Chat
  history is saved.
- **Progress**: mastery for each course and concept, your study streak, a chart of quizzes
  over the last four weeks, and an AI weekly summary (strong areas, weak areas, what to study
  next).
- Light and dark mode, a mobile layout, empty states, and loading and error states with a
  retry button for every AI action.

## Run it

1. Download the neojac 0.6.11 binary for your platform from the
   [v0.6.11 release](https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11) and put it at
   `.tools/neojac`, or have `neojac` on your `PATH`.
2. Give it an OpenAI key, either as `OPENAI_API_KEY` in the environment or in a `.env` file:

   ```sh
   ENV_FILE=/path/to/.env scripts/run.sh
   ```

   `scripts/run.sh` reads only `OPENAI_API_KEY` from that file (default `./.env`), then builds
   and serves the app at http://127.0.0.1:9020/. Set `JAC_STUDYGRAPH_LISTEN` to change the
   address.

The model is set in `jac.toml` under `[llm.openai]` (default `gpt-5.4-mini`). All data is
kept in the app's graph store under `.jac/`, so a restart loses nothing.

`samples/` has a typed lecture, a one-page PDF and a whiteboard photo to try.

## Layout

| Path | What it holds |
|---|---|
| `archwire.jac` | Layers, spaces and the import wiring between modules |
| `types.jac` | The shapes sent between the server and the page |
| `svc/` | The server: data model, courses, notes, concepts, quizzes, tutor, progress and the AI prompts (`svc/ai.jac`) |
| `ui/`, `pages/`, `web.jac` | The page: sign-in screen, shell, and one module for each tab |
| `styles/site.css` | Styles, light and dark themes |

Each module's bodies are in an `impl/` folder next to it.

Every endpoint finds data only through the signed-in user's own root, so one user can never
read or change another user's courses.
