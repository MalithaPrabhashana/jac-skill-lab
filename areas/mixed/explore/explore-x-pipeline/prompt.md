Build a small multi-step writing agent in Jac using graph features and byLLM.
- Step nodes (outline, draft, review) are connected in order.
- A walker carries the topic and a list of notes. At each step it calls that step's `by llm` function
  with the topic and the notes so far, and appends the result to the notes.
- After review, if the review says "revise", the walker goes back to draft once; otherwise it stops.
- Print the notes at the end.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
