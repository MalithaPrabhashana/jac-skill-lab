Write a product-review analyser in Jac using byLLM.

Contract (exact names):
- `enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }`
- `obj Review` with fields `sentiment: Sentiment`, `stars: int` (1 to 5), `complaint: str | None`
  (the feature the reviewer complains about most, or None when there is no complaint).
- `def analyse(text: str) -> Review`, implemented by the model with `by llm`.
- `def safe_analyse(text: str) -> Review`: calls `analyse`; if the model's answer cannot be converted
  into a Review, return `Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None)` instead of failing.
  Other errors must not be swallowed.
- `def complaints(texts: list[str]) -> list[str]`: the complaints from `safe_analyse` of each text,
  in order, skipping reviews with no complaint.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
