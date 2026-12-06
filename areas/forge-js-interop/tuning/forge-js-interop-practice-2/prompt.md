Build me a journal app where I can sign up, log in, and write entries. While I'm writing a new
entry, if I accidentally reload the page or the tab closes before I hit save, I want whatever I'd
typed so far to still be sitting there when I come back, so I never lose a half-written entry.
Once I actually save an entry, I don't want its leftover draft text to keep reappearing in the box.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
