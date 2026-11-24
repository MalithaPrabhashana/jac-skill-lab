Build a shared shopping list web app in Jac.
- An input with placeholder "Item" and a button "Add" add an item to the list; empty or blank names are ignored.
- Every item shows its name and a "Remove" button that deletes it from the server.
- Items are stored on the server graph and still show after a page reload.
- When the list is empty the page shows "Nothing to buy".

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
