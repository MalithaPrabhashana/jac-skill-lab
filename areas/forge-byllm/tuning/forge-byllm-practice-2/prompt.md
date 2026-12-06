I manage a few short-term rental listings and guests message me constantly through different
channels about check-in questions, complaints, and requests. Build me an app where I can paste in
one of these messages and get back a short title, the key points, and whether the guest sounds
positive, negative, or neutral overall, so I can tell what's going on without rereading the whole
thing. Keep a running log of every message I've triaged so I can find it again later, and I only
want to see my own log, not another host's.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
