# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Students upload lecture notes (PDF, text/Markdown, or photos of handwritten notes and
whiteboards). StudyGraph reads them, extracts key concepts, links them into a knowledge
graph, quizzes the student on weak spots with spaced repetition, and offers a tutor chat
that answers only from the student's own notes.

## Running it

```sh
scripts/dev.sh                 # builds and serves on http://127.0.0.1:9060/
```

`scripts/dev.sh` reads **only** `OPENAI_API_KEY` from
`~/Work/testing-apps/.env` (override the file with
`STUDYGRAPH_ENV_FILE`, or export `OPENAI_API_KEY` yourself), and listens on
`JAC_WEB_LISTEN` (default `127.0.0.1:9060`). The neojac binary lives in `.neojac/bin/neojac`
(git-ignored; download `neojac-0.6.11-macos-aarch64.gz` from the v0.6.11 release to recreate it).
The model is `gpt-5.4-mini`, set in `jac.toml` under `[llm.openai]`; `JAC_LLM_MODEL` overrides it.

Data (graph, accounts, uploaded files) is kept in `.jac/data/web/`, so a reload or restart
loses nothing. `neojac run web --fresh` starts empty (the old data is moved aside).

Other commands, from the project root:

```sh
.neojac/bin/neojac check web       # type-check and lint everything
.neojac/bin/neojac test            # unit tests (store, quiz, progress, tutor)
.neojac/bin/neojac fmt --check .   # formatting
.neojac/bin/neojac build web       # build dist/web-macos-aarch64
```

## How it is put together

`archwire.jac` declares one app, `web`: a native server space `api` and a React browser
space `site` that it serves.

| Module | Role |
|---|---|
| `model.jac` | Types exchanged between server and pages |
| `store.jac` | The graph each user keeps under their own root: `Course`, `Note`, `Concept`, `Quiz`, `ChatLog`, `Summary`, `Activity`, joined by typed edges (`HasNote`, `HasConcept`, `FromNote`, `Relates(kind)`, ...) |
| `ai.jac` | Every language-model call, declared `by llm()` with `sem` instructions |
| `courses.jac`, `notes.jac`, `concepts.jac`, `quiz.jac`, `tutor.jac`, `progress.jac` | The `:prot` endpoints for each part of the app |
| `web.jac`, `pages/index.jac`, `ui/*.jac` | The page: sign-in, sidebar, and one component per tab |

Bodies live in each module's `impl/` annex; tests in `*.test.jac`.

**Privacy.** Every endpoint is `:prot` (signed-in callers only) and reads data from the
caller's own `root`, so one user can never reach another's courses, notes, quizzes or chat;
a course id from someone else is simply "not found".

**Notes pipeline** (`notes.jac`, streamed to the page as `Progress` items): save the file →
read it (plain text is decoded; PDFs and images are given to the model as files and
transcribed) → extract concepts (the model is given the course's existing concept names and
told to reuse them) → merge by a normalized name key (case, articles, plurals) so duplicates
become one concept with several source notes → ask the model for `prerequisite of` /
`part of` / `related to` links. A failure is saved on the note with its message and a
**Retry** button resumes from the failed step.

**Spaced repetition** (`quiz.jac`, `schedule`): after each answer with score `s` in 0–1,
`mastery ← (mastery + s) / 2`. If `s ≥ 0.6` the review interval becomes 1 day, then grows
×2.5 (s ≥ 0.85) or ×1.6; otherwise it resets to 0 and the concept is due again at once.
A quiz takes up to 10 due concepts, lowest mastery first (topped up with the soonest-due).
Map colours: red = weak (< 40% or never quizzed), yellow = learning, green = strong (≥ 75%).

**Tutor** (`tutor.jac`): notes are split into passages; the question's words pick the best
passages, labelled per note (`[N1]`, `[N2]`), and only those plus the related concept
definitions are given to the model, which must cite labels and say when the notes don't
cover a question. Answers stream piece by piece; cited notes are shown as chips and the
conversation is kept per course.

**Progress** (`progress.jac`): mastery per concept and per course, a study streak from the
days with any activity (uploads, answers, questions), quizzes per day over 30 days, and an
AI weekly summary (strong areas, weak areas, next steps) kept until refreshed.

## Samples

`samples/` holds a Markdown lecture, a PDF and a whiteboard-style PNG for trying the app.
