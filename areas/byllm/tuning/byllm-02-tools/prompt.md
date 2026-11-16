Write a unit-conversion assistant in Jac using byLLM tools.

Contract (exact names):
- `def km_to_miles(km: float) -> float` (1 km = 0.621371 miles), ordinary function.
- `def kg_to_pounds(kg: float) -> float` (1 kg = 2.20462 pounds), ordinary function.
- `def c_to_f(celsius: float) -> float`, ordinary function.
- `def ask(question: str) -> str`, implemented by the model with `by llm`. The model must be able to
  call the three conversion functions as tools, and must be told what each tool does.
- `def ask_all(questions: list[str]) -> list[str]`: answers each question with `ask`, in order.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
