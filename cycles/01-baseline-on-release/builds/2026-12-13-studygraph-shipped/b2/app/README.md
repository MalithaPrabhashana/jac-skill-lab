# StudyGraph

An AI study companion. Upload lecture notes, see their concepts as a linked map, get quizzed on
the weak ones with spaced repetition, and ask a tutor that answers only from your notes.
Built with neojac 0.6.7.

## Run it

```sh
./run.sh            # http://127.0.0.1:8620
```

`run.sh` uses the neojac binary in `.tools/bin` and reads only `OPENAI_API_KEY`, from the
environment or else from the file `STUDYGRAPH_ENV` names. The key is never written to the project.

| Variable | Does |
|---|---|
| `JAC_WEB_LISTEN` | Where to listen, `127.0.0.1:8620` by default |
| `JAC_LLM_MODEL` | The OpenAI model, `gpt-6-luna` by default (`jac.toml`) |
| `JAC_WEB_DATA` | Where data is kept, `.jac/data/web` by default |

On a fresh clone, put the v0.6.7 release binary at `.tools/bin/neojac` and run `neojac install` once.
`neojac test` runs the unit tests and `neojac check web` checks the whole app.

## How it is laid out

| Where | What |
|---|---|
| `model.jac` | Types the server and the pages share |
| `srs.jac`, `text.jac`, `force.jac` | Pure logic, with tests: reviews and streaks, matching and ranking text, map layout |
| `svc/store.jac` | The graph each user owns: courses, notes, concepts, links, quizzes, chat |
| `svc/brain.jac` | Every question the app asks the AI |
| `svc/reading.jac`, `svc/pdf.jac` | Reading notes in the background, with progress and resume |
| `svc/mapping.jac`, `quiz.jac`, `chat.jac`, `progress.jac`, `api.jac` | The endpoints |
| `ui/`, `pages/`, `styles/` | The front end |

Function bodies are in the `impl/` directory beside each module.

## Rules worth knowing

- **Privacy.** Everything hangs off the signed-in user's own root, and every ID a page sends is
  looked up from there, so another user's ID finds nothing.
- **Mastery** moves halfway to each answer's score. Below 40% is weak, below 75% learning, then strong.
- **Next review.** A score of 0.8 or more waits 1 day, then 3, then doubles up to 120. From 0.5 it
  waits 1 day. Lower is due again at once.
- **Streak.** Days in a row with an answered quiz question, in any course, in the student's own time zone.
- **Merging.** The AI is shown the concepts a course has and says which are the same idea; names
  that differ only in case, plural or an abbreviation in brackets merge as well.
