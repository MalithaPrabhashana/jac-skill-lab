Write a travel-expense reader in Jac using byLLM.

Contract (exact names):
- `enum Kind { MEAL, TRAVEL, LODGING, OTHER }`
- `obj Expense` with fields `kind: Kind`, `amount: float`, `merchant: str`.
- `def read_receipt(text: str) -> Expense`, implemented by the model with `by llm`.
  The model must be told what the function does: "Read one receipt and extract the expense."
  and what the amount field is: "Total paid, in US dollars."
- `def currency(text: str) -> str | None`, implemented by the model with `by llm`: the ISO code of the
  currency the receipt was paid in, or None when the receipt does not say.
- `def try_read(text: str) -> Expense | None`: calls `read_receipt`; returns None when the model's answer
  cannot be converted into an Expense. Any other error must still be raised.
- `def totals(receipts: list[str]) -> dict[str, float]`: reads each receipt once with `try_read` and sums
  the amounts per kind name (for example `{"MEAL": 42.5, "TRAVEL": 120.0}`). Unreadable receipts and kinds
  with no receipts are left out.
- `def over_limit(receipts: list[str], limit: float) -> list[str]`: reads each receipt once with
  `read_receipt` and returns the merchants of the expenses whose amount is above `limit`, in receipt order.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
