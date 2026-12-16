# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.7.
Students upload lecture notes (PDF, text, or photos of handwritten notes or a whiteboard);
StudyGraph reads them, pulls out the key concepts, links them into a knowledge graph,
quizzes the student on their weak spots with spaced repetition, and has a tutor chat that
answers only from the student's own notes.

## Run it

```sh
neojac install                       # once: the page's npm packages
OPENAI_API_KEY=... JAC_STUDYGRAPH_LISTEN=127.0.0.1:8741 neojac run studygraph
```

Open the printed address, create an account, create a course and upload notes.
`neojac build studygraph` writes a single self-contained program to `dist/`.

The app's AI features use OpenAI through neojac's `openai` model plugin (`jac.toml`):
`gpt-4.1-mini` for reading notes, extracting concepts, writing and grading quizzes,
the tutor and the weekly summary, and `gpt-4.1` for finding links between concepts.
The key is read from `OPENAI_API_KEY` where the server runs and is never stored.

Data (graph, accounts, uploaded files) is kept in `.jac/data/studygraph/`, or wherever
`JAC_STUDYGRAPH_DATA` points. `neojac run studygraph --fresh` starts empty (old data is
moved aside, not deleted).

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | The spaces (`api` native server, `site` React pages), the app, and every import wire |
| `types.jac` | Objects that cross between server and pages |
| `svc.jac` + `impl/svc.*.impl.jac` | Server endpoints and data model: courses, notes, concepts, quizzes, tutor, progress |
| `ai.jac` | Every model call, as `by llm()` functions with their `sem` instructions |
| `pages/` | Routes: `/` (courses) and `/course/:id/:tab`, plus the layout with the sidebar and sign-in |
| `ui/` | The five tabs (notes, map, quiz, tutor, progress) and shared pieces |
| `styles/site.css` | Light and dark themes, responsive layout |

## How it works

- **Privacy.** Every endpoint is `:prot` and works from the caller's own `root`; a course,
  note, concept or quiz id is looked up only among the caller's own nodes, so one user can
  never reach another's data.
- **Processing.** A note is uploaded as a `File`, then `process_note` streams its progress:
  PDFs and images are transcribed by the model, text is read directly; concepts are
  extracted and merged with existing ones (normalised name plus the model's `same_as`
  hint); then links (`prerequisite_of`, `part_of`, `related_to`) are found. A failed or
  interrupted note keeps its state and shows Retry / Resume.
- **Quizzes.** Up to 10 due concepts, weakest first. Questions are written from excerpts of
  the student's notes; short answers are graded by the model (0-1). Mastery moves halfway
  towards each score; a score of at least 0.6 schedules the next review 1 day, then 3 days,
  then about 2-2.5x further out, a lower score brings the concept back tomorrow.
- **Tutor.** The most relevant note excerpts (keyword overlap) are given to the model, which
  must cite notes as `[1]`, `[2]` and say when the notes do not cover a question. Answers
  stream to the page; history is kept per course.
- **Progress.** Mastery per concept and course, study streak (days with an upload, quiz or
  tutor question), quizzes per day for 30 days, and an AI weekly summary cached per day.

## neojac notes

- A function that returns `JsxElement` compiles as a component taking props, so it must be
  used as a tag (`<StatusBadge status={...} />`), never called as a plain function.
- An `[llm.models.<Class>]` table made the browser space's check fail in 0.6.7, so the
  stronger model is chosen per call with `by llm(model="gpt-4.1")`.
