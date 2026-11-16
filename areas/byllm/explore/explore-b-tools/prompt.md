Write a unit-conversion assistant in Jac using byLLM tools.
- Ordinary Jac functions convert km to miles, kg to pounds, and Celsius to Fahrenheit.
- A function answers a natural-language question (like "how many pounds is 70 kg?") with `by llm`,
  and can call those conversion functions as tools.
- The demo should show the assistant calling a tool and using its result.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
