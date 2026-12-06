Build me a small ticket tracker for our support desk. I want to sign in, log tickets with a
title and a description, and give each one a ticket number that keeps counting up across our
whole team and never repeats, even as my teammates log their own tickets. I should be able to
mark a ticket resolved or delete one I don't need, and everything needs to still be there
whenever I come back.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
