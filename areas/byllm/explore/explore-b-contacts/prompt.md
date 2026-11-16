Write a contact extractor in Jac using byLLM (`by llm`).
- A Contact object with name, email, and an optional phone number.
- A function that takes free text (like an email signature block) and returns a list of Contacts using `by llm`.
- A second function that returns the single most senior person's name, or None if the text has nobody.
- Describe everything the model needs to know.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
