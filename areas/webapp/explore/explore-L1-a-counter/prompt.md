Build a click counter web app in Jac whose count is kept on the server.
- The page shows the current count as "Count: N" and a button labelled "Add one".
- Clicking the button increases the count by one on the server and the page shows the new value.
- The count is stored in the server graph, so reloading the page (or restarting the server) keeps it.
- A second button "Reset" sets the count back to 0.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
