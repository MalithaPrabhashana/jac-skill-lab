Build a story-to-graph tool in Jac using byLLM and graph features.
- A `by llm` function reads a short story and returns a list of characters (name, role) and a list of
  relationships (from name, to name, kind), as objects.
- Turn that result into a graph: a Character node per character and a typed edge per relationship
  that stores the kind.
- A walker lists, for one character, everyone they have a relationship with and the kind.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
