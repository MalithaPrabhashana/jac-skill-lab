Build me a trip planner where I keep a list of the places I travel between and the roads that
connect them, each road with a distance. I want to pick a starting place and a destination and see
the shortest route between them: the stops along the way, in order, and the total distance. I'd
like to sign up and log in so the map is mine.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
