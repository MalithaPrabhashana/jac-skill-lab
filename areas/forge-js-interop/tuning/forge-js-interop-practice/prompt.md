Build me a workout log where I can sign up, log in, and jot down workouts with a name and how
many seconds I spent on them. On any workout, I want to start a live countdown and watch the time
count down second by second until it hits zero. I'd like to be able to run more than one countdown
at once for different workouts without them interfering with each other, and start a workout's
countdown again once it has finished.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
