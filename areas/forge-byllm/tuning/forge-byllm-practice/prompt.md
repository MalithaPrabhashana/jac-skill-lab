I read a lot of long emails, articles, and meeting notes, and I don't always have time to get
through them. Build me an app where I can paste in a block of text and get back a short title, a
few key points, and whether it reads as positive, negative, or neutral overall. I'd like to keep a
running list of everything I've summarized so I can come back to it later, and I only want to see
my own list, not anyone else's.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
