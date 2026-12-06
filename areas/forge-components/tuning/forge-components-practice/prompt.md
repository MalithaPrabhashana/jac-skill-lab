Build me a scoreboard for game night. I want to sign up, log in, and add players by name, where
each one gets their own card starting at a score of zero. Each player's card should have a button
that adds a point to that player the moment I click it, and a separate button that resets just
that player's score back to zero without touching anyone else's score.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
