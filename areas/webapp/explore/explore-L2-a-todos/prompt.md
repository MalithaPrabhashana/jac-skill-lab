Build a personal to-do web app in Jac.
- Users sign up and log in with Jac's built-in accounts (username and password); each user sees only their own to-dos.
- Add a to-do with an input (placeholder "What needs doing?") and an "Add" button; blank titles are rejected with the message "Title is required".
- Each to-do can be ticked done or not done with a checkbox, and deleted with a "Delete" button. Done items are shown struck through.
- Filter buttons "All", "Active" and "Done" choose what is listed, and the page shows "N left" (count of not-done to-dos).
- Data lives on the server graph. Put the server code in its own module, separate from the UI components.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
