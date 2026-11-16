Write a citation graph for research papers in Jac, using nodes, edges, a walker and byLLM to tag each
paper's field.

Contract (exact names):
- `enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }`
- `node Paper` with `title: str`, `abstract: str` and `field: Field | None` (default None).
- `edge Cites` from a paper to a paper it cites, with a field `year: int` (the year of the citation).
- `def cite(a: Paper, b: Paper, year: int) -> None`: record that `a` cites `b`.
- `def classify(abstract: str) -> Field`, implemented by the model with `by llm`. The model must be told:
  "Pick the research field of a paper from its abstract."
- `def tag_from(start: Paper) -> int`: using a walker, go through `start` and every paper it cites,
  directly or indirectly. Each paper that has no field yet gets one from `classify` (called once with that
  paper's abstract). Papers that already have a field are not sent to the model, but the walk still goes
  on through them. Returns how many papers were tagged. Citations can form loops.
- `def in_field(start: Paper, field: Field) -> list[str]`: titles of `start` and every paper it cites
  directly or indirectly whose field is `field`, sorted. Does not call the model.
- `def cited_by(p: Paper) -> list[str]`: titles of the papers that cite `p`, sorted.
- `def recent_refs(p: Paper, since: int) -> list[str]`: titles of the papers `p` cites directly with a
  citation year of `since` or later, sorted.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
