# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11. Upload lecture notes (PDF, text, or photos of handwritten notes and whiteboards). StudyGraph pulls out the key concepts, links them into a concept map, quizzes you with spaced repetition, answers questions from your own notes, and tracks your progress.

## Run it

```sh
# neojac 0.6.11 must be at .tools/neojac (or set NEOJAC=/path/to/neojac)
./.tools/neojac install           # once: installs the browser packages
./scripts/run.sh                  # builds, then serves on http://127.0.0.1:9240
```

`run.sh` reads `OPENAI_API_KEY` from the environment. If it isn't set there, it reads it from `ENV_FILE` (by default the `.env` five folders up, `testing-apps/.env`). Settings:

| Variable | Default | Meaning |
|---|---|---|
| `JAC_STUDYGRAPH_LISTEN` | `127.0.0.1:9240` | Address to serve on |
| `JAC_STUDYGRAPH_DATA` | `.jac/data` | Where accounts and all study data are stored |
| `JAC_FRESH=1` | | Set the existing data aside and start empty |

The model is set in `jac.toml` (`[llm.openai] model = "gpt-4.1-mini"`).

## What's where

| Path | What it holds |
|---|---|
| `archwire.jac` | Architecture: layers, the server and browser spaces, and every import between modules |
| `types.jac` | Data shapes shared by the server and the browser |
| `server/store.jac` | The graph: courses, notes, concepts, links, quizzes, chat, reports; spaced repetition (`review`) |
| `server/ai.jac` | Every prompt sent to the model |
| `server/notes.jac` | Uploading and processing notes (read → extract → merge duplicates → link), streamed as progress |
| `server/knowledge.jac` | Merging concepts across notes, validating and saving links, note excerpts |
| `server/concepts.jac` | Concept map, concept details, AI-suggested missing links |
| `server/quiz.jac` | Picking due concepts weakest first, writing and grading quizzes, results |
| `server/tutor.jac` | Retrieval over the course's notes and the streamed, cited tutor answer |
| `server/progress.jac` | Mastery, streaks, activity per day, and the weekly AI summary |
| `pages/`, `ui/` | The React pages and components; `ui/site.css` holds the design system (light and dark) |

Each module's function bodies are in its `impl/` folder.

## How it works

- **Privacy:** every endpoint is `def:prot`, so it runs for the signed-in user against their own graph root. Another user's course id gives "not found".
- **Spaced repetition:** each answer is scored from 0 to 1. Mastery is a moving average (`0.6·old + 0.4·score`). A score of 0.6 or more sets the next review 1 day out, then 3 days, then about `interval × (1.5 + mastery)` days, capped at 60. A lower score brings the concept back tomorrow. A quiz takes up to 10 due concepts, weakest first.
- **Grounding:** quiz questions are written from excerpts of the student's notes. The tutor gets the best-matching note passages labelled `[S1]…`, cites them, and the citations are turned into note names. When no passage covers the question, the tutor says so.
- **AI failures:** every AI step catches the model's error and shows a plain message with a Retry button. A failed upload can be retried, a failed tutor answer can be re-asked, and a failed grade isn't saved.
