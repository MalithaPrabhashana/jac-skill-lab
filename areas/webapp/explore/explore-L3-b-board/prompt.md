Build a team task board (kanban) web app in Jac.
- No login: one shared board. The board has three columns "To do", "Doing" and "Done", stored on the server graph as column nodes, with each card connected to its column.
- A card has a title, an optional assignee name, and a priority (low, normal, high). Add cards with a form at the top of the board (inputs with placeholders "Card title" and "Assignee", a priority select, an "Add card" button); new cards go in "To do".
- Each card has buttons to move it to the previous or next column ("<" and ">") and a "Delete" button. Moving a card must re-connect it to the new column on the server.
- A second page `/stats` shows, for each column, the number of cards, and for each assignee, how many cards they have that are not done. Both pages share a navigation bar with links "Board" and "Stats".
- Data lives on the server graph; at least one endpoint must be a walker that visits the columns and their cards. Organise the code over several files: server modules, separate components, and pages.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed; use only what is there.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the working app at http://localhost:8000 (stop any server you started before you finish).
