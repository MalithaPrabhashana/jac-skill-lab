I run a small bakery-supply shop and customers send me feedback by email and text message. I want
to paste in what a customer wrote and get back a short subject line, the main points they raised,
and whether the message reads as positive, negative, or neutral overall, so I can skim for problems
without rereading everything. I'd like a running log of every piece of feedback I've entered so I
can look back at it later, and I only want to see my own log, not anyone else's.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
