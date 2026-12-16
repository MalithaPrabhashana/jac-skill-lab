# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Upload lecture notes (PDF, text, or photos of handwritten notes and whiteboards) into a
course. StudyGraph then:

- pulls out the key concepts and links them into a concept map
- quizzes you on the concepts that are due, weakest first, using spaced repetition
- answers your questions from your own notes, citing the notes it used
- tracks your progress, and writes you a weekly summary

## Run it

1. Get the neojac 0.6.11 binary for your platform from the
   [v0.6.11 release](https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11) and put it
   at `bin/neojac`.
2. Make sure an OpenAI key is available. Either:
   - export `OPENAI_API_KEY`, or
   - set `STUDYGRAPH_ENV` to an env file that holds an `OPENAI_API_KEY=` line. By default
     this is the `.env` five directories up. Only that one line is read.
3. Start the app:

   ```sh
   scripts/run.sh
   ```

   This builds the app and serves it on http://127.0.0.1:9040. To use another address,
   set `JAC_WEB_LISTEN`.

All data (accounts, the graph, uploaded files) is kept in `.jac/data/web/`, so it
survives a restart.

## How it is put together

| Path | What it holds |
| --- | --- |
| `archwire.jac` | Layers (backend/frontend), spaces (native API + browser site) and every import wire |
| `common/types.jac` | The objects passed between the server and the pages |
| `server/graph.jac` | Nodes under each user's root: Course → Note, Concept (with `Rel` edges), Quiz, ChatLog; the spaced-repetition rule |
| `server/ai.jac` | Every language-model call (`by llm`), with its prompt written as `sem` strings |
| `server/notes.jac` | Upload, transcribe (PDF/image), extract and merge concepts, link them, with streamed progress |
| `server/concepts.jac` | The concept map, AI link suggestions, adding and removing links |
| `server/quiz.jac` | Picking due concepts, writing questions, grading, results |
| `server/tutor.jac` | Retrieval over note chunks and the streaming, citing tutor |
| `server/progress.jac` | Mastery per concept and per course, streaks, quiz history and the weekly summary |
| `pages/`, `ui/` | The React pages: layout with sidebar, course tabs, and the components they use |
| `styles/site.css` | Light and dark themes, plus the responsive layout |

Every endpoint is `def:prot`, which means it only works for a signed-in user, and it only
looks under that user's own root. Nobody can see another user's courses.

### Spaced repetition

Each answer gets a score from 0 to 1. Multiple-choice answers score 0 or 1. Short answers
are graded by the AI. The score then updates the concept:

- **Mastery:** the first review sets mastery to the score. After that, mastery becomes
  `0.6 × old + 0.4 × score`.
- **Score ≥ 0.8:** the review interval becomes 1 day, or the old interval × 2.5, up to
  60 days.
- **Score ≥ 0.5:** the interval becomes 1 day, or the old interval × 1.2, up to 30 days.
- **Score < 0.5:** the concept is due again in 10 minutes.

"Start quiz" takes up to 10 due concepts, lowest mastery first. If fewer than 10 are due,
it fills up with concepts that are not due yet.

The concept colors follow the same scale:

- red: below 0.5, or never quizzed
- yellow: 0.5 to 0.8
- green: 0.8 and above

### When the AI fails

Every AI action catches model errors. Note processing, link suggestions, quiz writing,
grading, the tutor and the weekly summary each show a clear message with a retry button.
