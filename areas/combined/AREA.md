# Area: combined

Apps that need several areas at once: a full-stack web app (login, pages) whose data is a graph
walked by a walker, with features implemented by a model through byLLM, split over several files.
No skill of its own. Arms load every area's skills together (`arms/today-all.arm`,
`arms/new-all.arm`) to test whether skills written one area at a time still work side by side, and
whether the agent opens the ones the task needs.

Grading is the webapp area's: `jac check .` (`check_whole_program`), `jac build`, UI checks in a
headless browser, hidden `jac test` tests. No real model: the task fixes two `MockLLM` demo models,
the tests swap them for their own and check what was sent, and the UI checks expect the demo answers.

| Task | Size | Parts |
|---|---|---|
| stress/combined-L4-01-linkednotes | reference about 400 lines in 8 files | notes with login and pages; LinksTo edges, a depth-limited walk with cycles; two `by llm` functions, one with a tool |
| stress/combined-L5-01-pronet | reference about 750 lines in 12 files, four server modules | a professional network: people, two-way Knows edges, companies with an edge field, posts and a feed, jobs; ranked friend-of-friend suggestions and shortest distance; two `by llm` functions, one with a tool; four routed pages with two id pages |
