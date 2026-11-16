Write a support-ticket triage helper in Jac using byLLM (`by llm`).
- An enum of priorities (LOW, MEDIUM, HIGH, URGENT) and an enum of categories (BILLING, BUG, ACCOUNT, OTHER).
- A function that takes ticket text and returns an object with priority, category and a one-line summary,
  using `by llm`. Describe the function, its parameter and each field for the model.
- Triage three sample tickets and print the results.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
