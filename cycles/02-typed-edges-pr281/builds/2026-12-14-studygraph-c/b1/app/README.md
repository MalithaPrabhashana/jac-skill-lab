# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Upload lecture notes (PDF, text, or photos of handwritten notes/whiteboards). StudyGraph
extracts the key concepts, links them into a knowledge graph, quizzes you with spaced
repetition (weakest first), and answers questions from your own notes with citations.

## Run

```sh
# put the neojac 0.6.11 binary at bin/neojac, then:
scripts/run.sh            # serves http://127.0.0.1:9001
```

`scripts/run.sh` reads only `OPENAI_API_KEY` from the env file
(`STUDYGRAPH_ENV_FILE`, default `~/Work/testing-apps/.env`), or uses `OPENAI_API_KEY` if already set. Set
`JAC_STUDYGRAPH_LISTEN` to change the address. Check the code with
`bin/neojac check studygraph`.

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | Layers, spaces (server `api`, browser `site`) and the wiring between modules |
| `model.jac` | Value types shared by server and browser |
| `svc.jac` + `impl/svc.*.impl.jac` | Graph nodes, AI functions and endpoints: notes, concepts, quiz, tutor, progress |
| `pages/` | Routes: shell/sidebar, overview, course with tabs |
| `ui/` | Tabs and shared components: notes, concept map, quiz, tutor, progress |
| `styles/site.css` | Light and dark theme, responsive layout |

## How it works

- **Data**: every user's courses hang off their own root, so nobody can read anyone
  else's notes. Everything (notes, files, concepts, quizzes, chat, summaries) is saved.
- **Processing**: PDFs and images are read by the model; text is split into chunks;
  concepts are extracted, merged with known ones, de-duplicated, and linked as
  *prerequisite of*, *part of* or *related to*.
- **Spaced repetition**: the first review sets mastery to 0.7 × score; later reviews
  average old mastery and the new score. A score of 0.8 or more grows the review
  interval ×2.5 (from 1 day, up to 60), 0.5–0.8 grows it ×1.2 (up to 30), and below
  0.5 the concept is due again in 10 minutes.
- **Tutor**: retrieves the most relevant note excerpts, streams an answer that cites
  them as [n], and says so when the notes don't cover the question.
- **AI failures** show a plain message with a Retry button; nothing is lost.
