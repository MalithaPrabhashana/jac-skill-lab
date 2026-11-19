Build a private journal web app in Jac.
- Users sign up and log in with Jac's built-in accounts; every entry belongs to its author, and nobody else can see or change it.
- Pages: `/login` (sign up and log in), `/` (the logged-in user's entries, newest first, each a link), `/entries/new` (form: title, body, and a comma-separated tags input), `/entries/<id>` (shows one entry with its tags, an "Edit" mode that saves changes, and a "Delete" button that returns to `/`).
- Visiting `/`, `/entries/new` or `/entries/<id>` while logged out goes to `/login`. A navigation bar shows "Journal", "New entry" and "Log out" when logged in.
- On `/` a search box (placeholder "Search") filters entries by words in the title or body, and clicking a tag shows only entries with that tag.
- `/` also shows a summary line "N entries, M tags" for the user.
- Data lives on the server graph. Organise the code over several files: server modules for the data and endpoints, separate components and pages.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
