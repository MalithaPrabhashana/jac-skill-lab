Build me a simple chat app where I can type a question and get an answer back. I want the
answer to appear on the page gradually, word by word, the way ChatGPT's replies type themselves
out, instead of popping up all at once. I'd like to keep a few separate conversations going and
be able to switch between them without losing any of them.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
