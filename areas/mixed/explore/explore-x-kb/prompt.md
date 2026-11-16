Build a small knowledge-base question answerer in Jac using graph features and byLLM.
- Topic nodes connect to Doc nodes (each doc has a title and text) and to related topics.
- A walker starting at a topic collects the docs of that topic and of topics directly related to it.
- A `by llm` function answers a question given the collected docs' text, returning an answer and the
  titles of the docs it used, as one object.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
