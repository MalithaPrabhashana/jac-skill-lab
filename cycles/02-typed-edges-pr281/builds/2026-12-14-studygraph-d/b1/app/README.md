# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Upload notes (PDF, text, or photos of handwritten notes) to a course. StudyGraph pulls
out the key concepts, maps how they connect, quizzes you with spaced repetition, answers
questions from your notes only, and tracks your progress.

## Run it

```sh
neojac build studygraph
OPENAI_API_KEY=sk-... JAC_STUDYGRAPH_LISTEN=127.0.0.1:9101 \
  ./dist/studygraph-macos-aarch64/studygraph
```

Open http://127.0.0.1:9101/ and sign up. The model is set in `jac.toml` (`[llm.openai]`).

## Layout

| Path | What it holds |
|---|---|
| `archwire.jac` | layers, spaces (server `api`, browser `site`) and every import between modules |
| `model.jac` | the data the server and the pages share |
| `svc/store.jac` | the persisted graph: Course, Note, Concept, Quiz, Question, Chat, Activity, Summary |
| `svc/ai.jac` | every model call (transcription, concepts, duplicates, links, quiz, grading, tutor, weekly summary) |
| `svc/courses.jac` | courses and notes; uploads start background processing |
| `svc/ingest.jac` | note processing: read → extract concepts → merge duplicates → link |
| `svc/concepts.jac` | concept map, concept detail, AI link suggestions |
| `svc/quiz.jac` | quizzes, grading and spaced repetition |
| `svc/tutor.jac` | streamed tutor chat grounded in the course's notes |
| `svc/progress.jac` | streak, quiz activity, per-course/per-concept mastery, weekly AI summary |
| `pages/`, `ui/` | the React pages and components; `styles/site.css` the theme (light and dark) |

Every endpoint is signed-in only and starts from the caller's own root, so each user sees
only their own data.

## Spaced repetition

Each answer scores 0–1. Mastery moves 45% of the way toward the score. A score of 0.6 or
more schedules the next review at 1 day, then 3 days, then the previous interval × (1.5 +
mastery). A lower score makes the concept due again right away. Mastery below 0.4 is weak
(red), below 0.75 learning (yellow), and above that strong (green).
