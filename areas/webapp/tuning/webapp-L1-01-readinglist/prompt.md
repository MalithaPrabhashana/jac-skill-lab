Build a reading-list web app in Jac: the server keeps the books on its graph, the page adds them and marks them finished.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed.

Contract (hidden tests import these names from `books.jac` and call them directly; UI checks drive the page in a browser):

- `books.jac` (server code):
  - `node Book` with fields `title: str` and `done: bool` (default `False`).
  - `def:pub add_book(title: str) -> Book | None`: trims the title. A blank title, or a title already on the list (compared case-insensitively after trimming), adds nothing and returns `None`. Otherwise it stores a new `Book` on the graph and returns it.
  - `def:pub list_books -> list[Book]`: every book, in the order added.
  - `def:pub finish_book(title: str) -> bool`: marks the book with that title (case-insensitive) done and returns `True`; returns `False` when there is no such book.
- `main.jac`: imports the server code and exports the page as `def:pub app`. The page at `/`:
  - a text input with placeholder `Book title` and a submit button `Add`; adding calls the server, clears the input, and refreshes the list. When the server adds nothing, the page shows `Not added`.
  - one entry per book showing its title. A book that is not done has a button `Finished`; a done book shows `(done)` after its title instead.
  - a line `N to read`, where N is the number of books not done.
  - books persist on the server, so they are still listed after a page reload.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the app at http://localhost:8000 (stop any server you started before you finish).
