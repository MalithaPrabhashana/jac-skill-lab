# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11. Students upload lecture notes as PDFs, text or photos. StudyGraph reads them, pulls out the key concepts, links them into a knowledge graph, quizzes the student on weak spots with spaced repetition, and has a tutor chat that answers only from the student's own notes.

## Running it

```sh
# neojac 0.6.11 lives in .neojac/ (git-ignored); install the web dependencies once
.neojac/neojac install
# the AI features need an OpenAI key in the environment (never put it in jac.toml)
export OPENAI_API_KEY=...
.neojac/neojac run studygraph            # serves the API and the site
```

Set `JAC_STUDYGRAPH_LISTEN=127.0.0.1:8881` to choose the address. The model is set in
`jac.toml` (`[llm.openai] model = "gpt-4.1-mini"`).

Checks: `.neojac/neojac check studygraph`, `.neojac/neojac check studygraph --space site`, `.neojac/neojac fmt --check .`

## Features

| Tab | What it does |
|---|---|
| Notes | Upload PDF, .txt/.md, pasted text or photos (.jpg/.png/.webp/.gif, plus a camera button on phones). Each note is read (the model transcribes PDFs and handwriting) and the concepts are extracted, with a live progress bar. Failed notes can be retried. |
| Concept Map | A force-directed graph of every concept, colored by mastery (red weak, yellow learning, green strong). Click a concept to see its definition, linked concepts, source notes and mastery. "Suggest links" asks the AI for missing relations, which you can accept one at a time. |
| Quiz | "Start quiz" picks 10 concepts that are due, weakest first. The AI writes multiple-choice and short-answer questions from your notes only, and grades short answers with a 0–1 score and an explanation. The results screen shows what to review next. |
| Tutor | Streaming chat grounded in the course's notes. It cites the notes it used (`[note title]`) and says plainly when the notes don't cover a question. History is kept per course. |
| Progress | Course and per-concept mastery, mastery per course, study streak, a chart of quizzes over the last 14 days, and an AI-written weekly summary (strong areas, weak areas, what to study next). |

Concepts from different notes are merged by a normalised key, so a concept that appears in several notes is stored once and lists every source note.

### Spaced repetition rule

- Mastery is the first score, then `0.6 × old + 0.4 × new` after each later answer.
- A score of 0.6 or more schedules the next review in 1 day, then 3 days, then the last interval × (1.5 + score).
- A score below 0.6 makes the concept due again now.
- Quizzes pick due concepts first, weakest first. A concept that has never been quizzed counts as 0.3.

## Architecture

`archwire.jac` declares the layers, the two spaces and every import wire.

- **api** (native server): `store` (graph nodes and edges under each user's own `root`), `brain` (every `by llm()` function and its `sem`s), `library` (courses and notes, and the processing stream), `conceptmap`, `quizzes`, `tutor`, `progress`.
- **site** (browser, React): `pages/*` (routes) and `ui/*` (components); `styles/site.css` holds the light and dark themes.
- `views.jac` holds the shared data shapes that cross between the two spaces.

Every endpoint is `def:prot`, so it runs against the signed-in caller's own `root`: a user can never reach another user's courses ("That course was not found"). When an AI call fails, the app shows a clear message with a Retry button; a short answer whose grading failed is kept so it can be retried.
