Build a ticket router in Jac that combines graph features and byLLM.
- Team nodes (billing, tech, sales) hang off a dispatcher node.
- Ticket nodes are created from text; a `by llm` function classifies each ticket's team (an enum).
- A walker carries a ticket from the dispatcher to the matching team node and attaches it there with an edge.
- A walker then reports how many tickets each team holds.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
