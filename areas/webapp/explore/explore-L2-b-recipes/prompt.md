Build a recipe book web app in Jac with several pages.
- `/` lists every recipe title as a link; `/recipes/<id>` shows one recipe (title, a list of ingredients, and the steps text) with a link "Back" to `/`.
- `/new` has a form (inputs with placeholders "Title", "Ingredients (comma separated)" and a textarea "Steps") and a "Save" button; saving stores the recipe on the server and goes to that recipe's page.
- A shared navigation bar on every page has links "Recipes" (to `/`) and "New recipe" (to `/new`).
- No login: everyone shares the same recipes. Data lives on the server graph. Put the server code in its own module.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
