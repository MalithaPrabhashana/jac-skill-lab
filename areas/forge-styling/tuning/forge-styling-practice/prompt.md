Build me a simple task list app. I want to sign up, log in, add tasks, and check them off when
they're done. I'd like to filter my list to show only what's left to do, and when I delete a task
I want to be asked to confirm first so I don't lose one by accident. I'd also like a dark mode
switch, and have it remembered the next time I visit.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
