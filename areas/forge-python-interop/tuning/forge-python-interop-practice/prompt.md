Build me a reminders app where I can sign up and log in. I want to add a reminder with a title
and jot the date down however feels natural to me, like just saying "Friday" or spelling out the
full date, and have it show up with a real calendar date and how many days away it is. Reminders
should be listed with the soonest one first, and I want to be able to delete the ones I don't need.
If I type something that isn't actually a date, tell me so instead of adding it.

Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
There is no internet. For any AI features an OpenAI-compatible API key is already set in the
environment; use the model `gpt-4o-mini`.
