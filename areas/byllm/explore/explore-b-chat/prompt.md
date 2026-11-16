Write a small multi-turn chat helper in Jac using byLLM.
- A chat function that keeps the conversation history across calls, with a short system prompt
  making it a polite cooking assistant.
- A function that summarises the conversation so far into three bullet points (a list of strings).
- Run a three-turn conversation, then print the summary and how many messages the history holds.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
