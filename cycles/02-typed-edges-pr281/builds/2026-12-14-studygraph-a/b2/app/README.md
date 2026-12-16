# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Upload your lecture notes (PDF, text or photos) to a course. StudyGraph pulls out the key concepts and links them into a concept map. It quizzes you on the concepts you are weakest in, using spaced repetition. A tutor answers questions only from your notes and cites them. A progress dashboard tracks your mastery and your study streak.

## Running it

1. Get the neojac 0.6.11 binary for your platform from the [v0.6.11 release](https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11). Put it at `.tools/neojac` (this folder is not committed). You can also point `NEOJAC` at a copy somewhere else.
2. Provide an OpenAI key. Either export `OPENAI_API_KEY`, or set `ENV_FILE` to a `.env` file that contains `OPENAI_API_KEY=...`. Only that variable is read from the file.
3. Start the app:

   ```sh
   ./scripts/run.sh            # http://127.0.0.1:8820
   PORT=8821 ./scripts/run.sh  # another port
   ```

The first run installs the web dependencies and builds the app. Data is kept in `.jac/data/studygraph`, so a restart or a page reload never loses anything.

The AI model is set in `jac.toml` (`[llm.openai] model = "gpt-4.1-mini"`).

## Features

| Tab | What it does |
| --- | --- |
| **Notes** | Upload PDFs, `.txt`/`.md` files or photos of notes (PNG, JPG, WebP, GIF), or paste text. Processing shows live progress through four steps: reading, extracting concepts, merging duplicates across notes, and finding links. A failed note can be retried. |
| **Concept Map** | An interactive graph. Concepts are coloured by mastery: red is weak, yellow is learning, green is strong. A dashed outline means the concept hasn't been quizzed yet. Click a concept to see its definition, linked concepts, source notes and mastery. "Suggest missing links" asks the AI for links you can add or dismiss. |
| **Quiz** | A quiz covers 10 concepts that are due for review, weakest first. Questions are a mix of multiple choice and short answer, written only from your notes. The AI grades short answers with a 0–1 score and an explanation. The results screen lists what to review next. |
| **Tutor** | A chat for each course. Answers stream in, cite the note they came from, and say so when your notes don't cover the question. The chat history is saved, and a failed answer can be retried. |
| **Progress** | Shows your study streak, mastery per concept and per course, a chart of quizzes over the last 30 days, the days you studied, and an AI weekly summary (strong areas, weak areas, what to study next). |

**Spaced repetition rule.**
- Every answer scores q between 0 and 1, and mastery becomes 0.6 × old mastery + 0.4 × q.
- If q ≥ 0.6, the review interval grows: 1 day the first time, then × 2.5 (if q ≥ 0.85) or × 1.6, up to 60 days.
- A lower score brings the concept back in 10 minutes.
- Bands: strong is at least 75% mastery, learning is at least 40%, weak is below that.

Other features: light and dark mode, and a mobile layout with a slide-out course list. Every user sees only their own courses.

## Layout

- `archwire.jac`: the app's layers, its spaces (native server and browser front end), and every import wire between modules.
- `model.jac`: the shapes the server sends to the pages.
- `server/`
  - `store.jac`: the graph nodes and edges, and the ownership checks.
  - `ai.jac`: everything the app asks the language model.
  - `courses`, `concepts`, `quiz`, `tutor`, `progress`: the endpoints.
- `ui/`, `pages/`, `web.jac`, `styles/site.css`: the React front end.
- Function bodies live in the `impl/` folder next to each module.

Check the project with `./.tools/neojac check studygraph`. Format it with `./.tools/neojac fmt --fix .`.
