# StudyGraph

StudyGraph is an AI study companion built with [neojac](https://github.com/jaseci-labs/neojac) **v0.6.11**. Students upload notes (PDF, text or photos). The AI pulls out the concepts and the links between them and shows them as a concept map. Students can then quiz themselves with spaced repetition, ask a tutor that answers only from their notes, and follow their progress.

## Run

```sh
neojac install                      # once: npm packages for the web space
export OPENAI_API_KEY=...           # used by the app's AI features
JAC_STUDYGRAPH_LISTEN=127.0.0.1:8901 neojac run studygraph
```

Open http://127.0.0.1:8901, sign up and create a course.

## Layout

| File | What it holds |
|---|---|
| `archwire.jac` | layers, spaces (`api` native server, `site` browser) and the import wires |
| `model.jac` | the plain objects the server and the pages share |
| `ai.jac` | every `by llm()` function: reading documents, extracting concepts and links, writing and grading quizzes, the streaming tutor, the weekly report |
| `svc.jac` | the graph (Course → Note → Concept, Link, Quiz, Chat) and every endpoint. All endpoints are `def:prot`, so each user only reaches their own root |
| `pages/` | routes `/` and `/course/:id/:tab` |
| `ui/` | the React components (shell, notes, concept map, quiz, tutor, progress, kit) |
| `styles/site.css` | the design system, light and dark |

## Spaced repetition

Each graded answer has a score from 0 to 1. The concept's mastery becomes `0.6 × old + 0.4 × score`. The next review is set like this:

- **score ≥ 0.8**: the interval goes 1 day → 3 days → ×2.5 each time, up to 60 days.
- **0.5 ≤ score < 0.8**: the interval stays the same (at least 1 day).
- **score < 0.5**: the streak resets and the concept is due again in 10 minutes.

"Start quiz" takes up to 10 due concepts, weakest first. If nothing is due, it starts a practice quiz on the weakest concepts.

Mastery levels: weak < 40% ≤ learning < 75% ≤ strong.
