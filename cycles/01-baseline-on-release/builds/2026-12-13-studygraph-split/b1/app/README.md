# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.7.
Students upload lecture notes (PDF, text/Markdown, or photos of handwritten notes and
whiteboards). StudyGraph reads them, extracts key concepts into a knowledge graph, quizzes
the student on weak spots with spaced repetition, and offers a tutor chat that answers only
from the student's own notes.

## Running it

The neojac 0.6.7 binary for macOS (arm64) lives in `.tools/neojac`, which git ignores.
To get it again:

```sh
mkdir -p .tools && cd .tools
gh release download v0.6.7 -R jaseci-labs/neojac -p 'neojac-0.6.7-macos-aarch64.gz*'
shasum -a 256 -c neojac-0.6.7-macos-aarch64.gz.sha256
gunzip neojac-0.6.7-macos-aarch64.gz && mv neojac-0.6.7-macos-aarch64 neojac && chmod +x neojac
```

Then, from the project root:

```sh
.tools/neojac install                                   # once: the page's npm packages
export OPENAI_API_KEY=...                               # the app's AI features use OpenAI
JAC_WEB_LISTEN=127.0.0.1:8700 .tools/neojac run web     # build and serve
```

Open http://127.0.0.1:8700/, sign up, create a course and upload notes.
Data is kept in `.jac/data/web/` (graph, accounts, uploaded files). `neojac run web --fresh`
starts empty and moves the old data aside.

The model is `gpt-4.1-mini` through neojac's `openai` llm plugin (`jac.toml`, `[llm.openai]`).
`JAC_LLM_MODEL` overrides it at run time.

## Layout

`archwire.jac` declares one app, `web`: a native `api` space (the server) and a React
`site` browser space (the pages).

| Module | Role |
|---|---|
| `model.jac` | Types that cross between server and pages (`CourseInfo`, `ConceptMap`, `QuizState`, ...) |
| `store.jac` | The graph: `Course`, `Note`, `Concept`, `QuizSession`, `ChatLog`, `WeeklyReport` nodes and their edges, ownership checks, the spaced-repetition rule |
| `ai.jac` | Every model call, written as `by llm()` functions with `sem` instructions |
| `courses.jac`, `notes.jac`, `concepts.jac`, `quiz.jac`, `tutor.jac`, `progress.jac` | `:prot` endpoints (signed-in callers only) |
| `pages/`, `ui/`, `styles/site.css` | The pages: layout with sidebar, login, overview, and the course page with its five tabs |

Bodies live in `impl/` annexes, as neojac's lint rules require.

## How the main features work

- **Privacy.** Every endpoint is `:prot`, and each caller's data hangs off their own `root`.
  Any id a page sends is resolved and then checked to belong to one of the caller's courses
  before it is used.
- **Processing notes.** `process_note` is a stream that reports progress to the page. PDFs
  and images are transcribed by the model, and text files are decoded directly. Concepts are
  extracted in 12k-character chunks. Duplicates merge by a normalised name key, and the model
  is also given the course's existing concept names so it reuses them. A second call then
  links the concepts (`prerequisite of`, `part of`, `related to`). Each step commits, so a
  failure keeps what was done and **Retry** carries on from there.
- **Spaced repetition.** Each answer scores 0–1. Mastery becomes `0.6·old + 0.4·score`, or
  just the score on the first review. A score of at least 0.6 schedules the next review after
  1 day, then 3 days, then `interval · (1.3 + mastery)` days. A lower score resets the streak
  and makes the concept due again in 10 minutes. A quiz takes up to 10 due concepts, weakest
  first: concepts the student failed come before ones never quizzed. When nothing is due,
  "Practice anyway" quizzes the weakest concepts.
- **Tutor.** Notes are split into passages and ranked by TF-IDF against the question (and the
  last turns, for follow-ups). The model sees only the top passages, must cite them as `[n]`,
  and must say when the notes don't cover the question. Answers stream to the page, and the
  chat is saved per course.
- **AI failures.** Every AI action catches the model error and returns a short, plain message.
  The page shows it with a Retry button.
