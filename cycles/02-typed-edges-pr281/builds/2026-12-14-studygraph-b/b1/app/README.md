# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Upload lecture notes (PDF, text/Markdown, or photos of handwritten notes and whiteboards). StudyGraph extracts
the key concepts and the relations between them, draws an interactive concept map, quizzes you with spaced
repetition, answers questions with a tutor grounded only in your notes, and tracks your progress.

## Features

- **Accounts & courses**: sign up, log in, log out; any number of courses, each with its own notes, concepts,
  quizzes and chat. Every endpoint checks that the course belongs to the signed-in user.
- **Notes**: drag-and-drop or paste. PDFs and images are read by the model (handwriting included), then
  concepts (name, definition, difficulty, source note) and relations (prerequisite of / part of / related to)
  are extracted. Duplicates across notes are merged. Live progress; failed processing shows a Retry button.
- **Concept map**: pan/zoom/drag graph coloured by mastery (red weak, yellow learning, green strong, grey new);
  click a concept for its definition, linked concepts, source notes and mastery; "Suggest missing links" asks
  the AI for links you can accept one by one.
- **Quizzes**: 10 due concepts, weakest first; a mix of multiple choice and short answer written only from your
  notes; short answers graded by AI (0–1 with an explanation); mastery and the next review date update with a
  simple spaced-repetition schedule; a results screen lists what to review next. Quizzes resume after reload.
- **Tutor**: per-course chat that answers only from your notes, cites the note it used (`[[Note title]]` chips),
  says when your notes don't cover something, streams its answer and keeps the history.
- **Progress**: course mastery, per-concept mastery, study streak, quizzes per day and average score charts, and
  an AI weekly summary (strong areas, weak areas, what to study next). The Overview page shows the streak and
  quizzes over time across courses.
- Light/dark mode, responsive layout with a drawer sidebar on mobile, empty, loading and error states with retry.

## Run it

```sh
# 1. the neojac 0.6.11 binary (kept out of git)
mkdir -p bin && gh release download v0.6.11 -R jaseci-labs/neojac -p 'neojac-0.6.11-macos-aarch64.gz' -O - | gunzip > bin/neojac && chmod +x bin/neojac

# 2. install web dependencies and build
./bin/neojac install
./bin/neojac build web

# 3. run (the app's AI features use OpenAI)
export OPENAI_API_KEY=sk-...
JAC_WEB_LISTEN=127.0.0.1:8860 ./dist/web-macos-aarch64
```

Open http://127.0.0.1:8860 and sign up. Data is stored in `.jac/data/web`, so it survives restarts.
The model is set in `jac.toml` (`[llm.openai] model`).

## Layout

| Path | What |
|---|---|
| `archwire.jac` | layers, spaces (server `api`, browser `site`) and the import wiring |
| `model.jac` | view objects shared by server and browser |
| `svc/data.jac` | graph nodes/edges and ownership helpers |
| `svc/ai.jac` | every `by llm` function (transcription, extraction, links, quiz writing, grading, tutor, summary) |
| `svc/courses.jac`, `concepts.jac`, `quiz.jac`, `tutor.jac`, `progress.jac` | endpoints |
| `pages/` | routes: `/login`, `/` (overview), `/course/<id>/<tab>` |
| `ui/` | shell, notes, concept map, quiz, tutor, progress, charts, shared states |
| `styles/site.css` | the whole stylesheet (CSS variables for light and dark) |
