# StudyGraph

An AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.7. Students upload
lecture notes (PDF, text/Markdown, or photos of handwritten notes and whiteboards). StudyGraph reads
them, extracts key concepts into a linked knowledge graph, quizzes the student on weak spots with
spaced repetition, and offers a tutor chat grounded only in the student's own notes.

## Run it

```sh
scripts/run.sh            # builds and serves on http://127.0.0.1:8720/
```

`scripts/run.sh` reads only `OPENAI_API_KEY` from `~/Work/testing-apps/.env` (override with
`STUDYGRAPH_ENV_FILE`, or export `OPENAI_API_KEY` yourself). It uses the neojac binary in
`.tools/neojac-0.6.7/` (override with `NEOJAC`). Set `JAC_STUDYGRAPH_LISTEN` to listen elsewhere.

The first time on a fresh clone, install the page's npm packages: `.tools/neojac-0.6.7/neojac install`.

Data (accounts, graph, uploaded files) is kept in `.jac/data/studygraph/`, so a restart or page
reload never loses anything.

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | Layers, the `api` (native server) and `site` (browser) spaces, the `studygraph` app, and every import wire |
| `model.jac` | Types shared by server and pages (`CourseInfo`, `NoteInfo`, `QuizInfo`, `ChatPiece`, ...) |
| `server/store.jac` | Graph nodes (`Course`, `Note`, `Concept`, `Quiz`, `Chat`, `StudyLog`), the `Relates` edge, the spaced-repetition rule, helpers |
| `server/ai.jac` | Every model call, as `by llm()` functions with `sem` instructions |
| `server/api.jac` | The HTTP endpoints, all `:prot` |
| `pages/` | `layout` (auth gate, sidebar, theme), `index` (course overview), `course` (`/course/:id/:tab`) |
| `ui/` | Components: `auth`, `notes`, `conceptmap` (cytoscape), `quiz`, `tutor`, `progress`, `common` |
| `styles/site.css` | Light and dark themes, responsive layout |

Function bodies live in each module's `impl/` annex, as neojac's lint rules require.

## How it works

- **Privacy.** Every endpoint is `:prot`, and every course is looked up from the caller's own `root`,
  so a user can never reach another user's courses, notes or files.
- **Reading notes.** Text files are decoded directly. PDFs and images are sent to the model as files
  and transcribed (`transcribe`). Processing is a stream (`process_note`) that reports each stage, so
  the Notes tab shows live progress; a note that fails keeps its error and can be retried, and a
  page reload resumes unfinished notes.
- **Concepts.** `extract_concepts` is given the course's existing concept names so it reuses them;
  the server also merges by a normalised key (case, punctuation, plurals), so one concept can have
  several source notes. `find_relations` links concepts as `prerequisite_of`, `part_of` or
  `related_to` (`Relates` edges).
- **Quizzes.** Up to 10 concepts, those due for review first, weakest first. MCQs are graded on the
  server (options shuffled server-side); short answers are graded by the model with a 0-1 score,
  what was right and what was missing.
- **Spaced repetition** (`apply_review` in `server/store.jac`): mastery is an exponential average of
  scores (60% old, 40% new). A score of 0.6 or more grows the interval 1 day, then 3 days, then
  `interval x ease`; a lower score resets it to 1 day and lowers the ease (floor 1.3).
  Colours: red under 40% or never reviewed, yellow under 75%, green from 75%.
- **Tutor.** The server picks the most relevant note excerpts by keyword scoring, tags them `S1..Sn`,
  and streams the model's answer. Once the answer is complete the server rewrites the tags into
  note titles and stores the cited notes. Questions the notes don't cover get a "your notes don't
  cover this" answer with no citation.
- **AI failures** come back as a plain message with a Retry button, on every AI action.

## Model

The `openai` plugin with `gpt-5.4-mini` (`[llm.openai]` in `jac.toml`; `JAC_LLM_MODEL` overrides it
at run time). The plugin's own default, `gpt-5-mini`, has been retired by OpenAI.
