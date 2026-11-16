Write a bank-account advisor in Jac using byLLM on an object.
- An Account object with owner, balance and a list of recent transactions (amounts).
- Normal methods to deposit and withdraw (withdraw refuses to go below zero).
- A method on Account, implemented with `by llm`, that answers a question about the account,
  using the account's own fields as context and able to call deposit and withdraw as tools.

No real model or API key is available. Use byLLM's MockLLM
(`import from jaclang.byllm.lib { MockLLM }`) with canned outputs so the demo runs offline.
Apart from that mock, write the code so it would work unchanged with a real model.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
