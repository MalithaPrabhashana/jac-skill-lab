Build me a notes app. I want to sign up and log in, write notes, and link notes to each other.
When I'm reading a note, show me the notes related to it, including ones connected through
other notes. I'd also like an AI to summarize a note for me and to answer questions about my notes.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For the AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
