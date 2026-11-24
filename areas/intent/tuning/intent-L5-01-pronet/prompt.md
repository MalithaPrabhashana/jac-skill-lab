Build me a small professional network, like a personal LinkedIn. I sign up and log in, and keep
a list of people, each with a headline and skills. I can connect people to each other, record
where someone works, and write posts as a person. A person's page should show their connections,
suggest people they might know (friends of friends, the ones with the most mutual connections
first), and show a feed of their connections' posts, newest first. I also want to keep a list of
job openings, have an AI rate how well a person fits a job, and ask the AI questions about my
network.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For the AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
