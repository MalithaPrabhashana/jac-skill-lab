Write a review analyser in Jac using byLLM.
- A Sentiment enum (POSITIVE, NEUTRAL, NEGATIVE).
- A function scoring a product review into a Sentiment with `by llm`.
- A function returning a 1-5 star rating as an int with `by llm`.
- A function that extracts the product feature the review complains about most, or None if there is no complaint.
- Handle the case where the model's answer cannot be converted: catch the error and fall back to NEUTRAL.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
