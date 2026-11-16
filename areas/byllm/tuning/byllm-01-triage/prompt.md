Write a support-ticket triage module in Jac using byLLM.

Contract (exact names):
- `enum Priority { LOW, MEDIUM, HIGH, URGENT }`
- `enum Category { BILLING, BUG, ACCOUNT, OTHER }`
- `obj Triage` with fields `priority: Priority`, `category: Category`, `summary: str`.
- `def triage(ticket: str) -> Triage`, implemented by the model with `by llm`.
  The model must be told what the function does: "Triage a customer support ticket."
  and what the summary field is: "One sentence, under 20 words."
- `def needs_escalation(ticket: str) -> bool`: an ordinary function that calls `triage` once and
  returns True when the priority is URGENT, or when it is HIGH and the category is BUG.
- `def count_by_category(tickets: list[str]) -> dict[str, int]`: triage each ticket once and count
  tickets per category name (for example `{"BUG": 2, "BILLING": 1}`); categories with no tickets are left out.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.

