Build me a simple notes app where I can sign up, log in, and write down notes with a title and
some text. I want to go back later, edit a note's text, and mark some notes as favorites, and
delete the ones I don't need anymore. Whatever notes, edits, or favorites I have should still be
there if I refresh the page or log out and log back in.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
