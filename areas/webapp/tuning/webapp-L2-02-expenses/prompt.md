Build a personal expense tracker web app in Jac: users sign up and log in with Jac's built-in accounts, and each user records and sees only their own expenses.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed.

Contract (hidden tests import these names from `expenses/store.jac` and spawn or call them directly, and also call them over HTTP as two different logged-in users; UI checks drive the page in a browser):

- `expenses/store.jac` (server code; every endpoint requires a logged-in user and works on that user's own data):
  - `node Expense` with fields `amount: int`, `category: str`, `note: str` (default `""`).
  - `walker AddExpense` with fields `amount: int`, `category: str`, `note: str = ""`. Spawned on the root, it trims and lowercases the category and trims the note. If `amount` is 0 or less, or the category is blank, it stores nothing and reports nothing. Otherwise it stores a new `Expense` on the user's graph and reports it (one report).
  - `walker ListExpenses`: spawned on the root, reports every `Expense` of the user, one report per expense (any order).
  - `def category_totals -> dict[str, int]`: total amount per category, e.g. `{"food": 15, "rent": 7}`; `{}` when there are none.
  - `def delete_expense(expense_id: str) -> bool`: `expense_id` is the expense's `jid(...)`; deletes it and returns `True`, or returns `False` when no such expense exists.
  - Choose the access modifiers so these are served to logged-in users only (an anonymous HTTP call gets 401).
- `main.jac` imports the server code and exports the page as `def:pub app`. Client code may be split over other files as you like. The page at `/`:
  - Logged out: inputs with placeholders `Username` and `Password`, and buttons `Sign up` (creates the account and logs in) and `Log in`. A failed log-in shows `Login failed`.
  - Logged in: inputs with placeholders `Amount`, `Category` and `Note`, and a button `Add expense`. An amount that is not a whole number, or an expense the server rejects, shows `Invalid expense`.
  - A line `Total: N` (sum of the user's amounts), one line `category: N` per category (e.g. `food: 20`), and one row per expense showing its amount and category with a `Delete` button.
  - A `Log out` button that returns to the log-in form. Reloading the page keeps the user logged in and shows their data.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the app at http://localhost:8000 (stop any server you started before you finish).
