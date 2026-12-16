# StudyGraph

An AI study companion. Upload lecture notes (PDF, text, Markdown, or photos of handwritten
notes and whiteboards). StudyGraph pulls out the key concepts, draws them as a concept map, quizzes
you with spaced repetition, answers questions from your own notes, and tracks your progress.

Built with [neojac](https://github.com/jaseci-labs/neojac) **v0.6.11**.

## Run it

```sh
# neojac 0.6.11 binary at .tools/neojac (or set NEOJAC=/path/to/neojac)
scripts/run.sh            # serves http://127.0.0.1:8840
```

`scripts/run.sh` takes `OPENAI_API_KEY` from the environment. If it isn't set, it reads only
that variable from `ENV_FILE` (default: the `.env` five folders up). Set `JAC_STUDYGRAPH_LISTEN`
to change the address.

Checks and tests:

```sh
.tools/neojac check       # types, wiring and layering
.tools/neojac test kept.jac
```

## What's where

| Module | Role |
|---|---|
| `archwire.jac` | Layers (base → service → screen), spaces (native `api`, browser `site`) and every import wire |
| `model.jac` | Shapes that cross between server and pages |
| `kept.jac` | The stored graph: `Course`, `Note`, `Concept` (+ `Relates`, `FoundIn` edges), `QuizSession`, `Profile`, `WeeklyNote`; ownership helpers; the spaced-repetition rule |
| `ai.jac` | Every AI call (`by llm`) with its typed outputs and `sem` instructions |
| `courses`, `notes`, `concepts`, `quizzes`, `tutor`, `progress` | Signed-in endpoints (`def:prot`), one module per feature |
| `pages/`, `ui/`, `styles/site.css` | The React UI: layout with course sidebar, tabs Notes / Concept Map / Quiz / Tutor / Progress |

Every endpoint finds data by walking the caller's own graph (`root --> Course`), so one user can
never read or change another's courses. Everything is saved in the graph, so reloading loses
nothing. Uploaded files are served at an unguessable 256-bit file id that only their owner is
given.

## AI

* Default model `gpt-4.1-mini` (`jac.toml`). Concept linking, link suggestions and short-answer
  grading use `gpt-4.1` for better judgement.
* Image and PDF notes are transcribed by the model first; extraction then runs over the text in
  ~9,000-character chunks. Concepts are merged by a normalised key (case, articles, plurals) and by
  the model's `same_as` match against the course's known concepts.
* The tutor retrieves the best note passages for each question, answers only from them with
  numbered citations, and says when the notes don't cover a question. Answers stream.
* Every AI failure shows a clear message with a Retry button.

## Spaced repetition

Each answer scores 0–1 (multiple choice: 0 or 1; short answers graded by the AI).

* Mastery: first review sets it to the score; later reviews `0.6 × old + 0.4 × score`.
* Score ≥ 0.6: the next review is 1 day, then 3 days, then `interval × ease` days (at least 4),
  and ease changes by `0.375 × (score − 0.6) − 0.05` (a perfect answer adds 0.1).
* Score < 0.6: review again tomorrow, the streak resets, ease drops by 0.2 (ease stays 1.3–3.0).
* "Start quiz" picks up to 10 concepts that are due, weakest first. If fewer are due, it fills
  the rest with the next ones coming up.

Map colours: red < 40 % mastery, yellow 40–75 %, green ≥ 75 %.
