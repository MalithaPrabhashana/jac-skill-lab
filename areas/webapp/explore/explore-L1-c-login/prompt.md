Build a small web app in Jac with sign-up, log-in and log-out, using Jac's built-in user accounts.
- When nobody is logged in, the page shows a form with inputs (placeholders "Username" and "Password") and two buttons, "Sign up" and "Log in". A failed log-in shows "Login failed".
- When logged in, the page shows "Welcome back" and a "Log out" button, plus a personal counter: a "Visits: N" line and a button "Visit" that increases N on the server.
- The counter belongs to the logged-in user: two different users each see their own count.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
