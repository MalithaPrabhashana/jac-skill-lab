Build a study planner web app in Jac: each user logs in, keeps their own courses, adds dated assignments to each course, ticks them off, and sees all open work on one page.

The project is already set up: `jac.toml` (kind web-app) is in the current directory and its npm packages are installed. There is no network, so no new npm or Python packages can be installed.

Contract (hidden tests import these names and call or spawn them directly, and also call them over HTTP as two different logged-in users; UI checks drive the pages in a browser):

- `planner/models.jac`:
  - `node Course` with field `name: str`.
  - `node Assignment` with fields `title: str`, `due: str` (a `YYYY-MM-DD` date) and `done: bool` (default `False`).
  - `obj DueItem` with fields `course: str` (the course name), `title: str`, `due: str`.
- `planner/api.jac` (server code; every endpoint below requires a logged-in user, works on that user's own data, and an anonymous HTTP call gets 401). Ids are `jid(...)` of the node.
  - `add_course(name: str) -> Course | None`: trims the name; a blank name or one the user already has (case-insensitive) returns `None`; otherwise stores and returns the course.
  - `list_courses -> list[Course]`: the user's courses in the order added.
  - `get_course(course_id: str) -> Course | None`.
  - `add_assignment(course_id: str, title: str, due: str) -> Assignment | None`: trims title and due. Returns `None` (and stores nothing) for an unknown course, a blank title, or a due date not of the exact form `YYYY-MM-DD` (four digits, `-`, two digits, `-`, two digits). Otherwise stores the assignment connected to its course (not to the root) and returns it.
  - `course_assignments(course_id: str) -> list[Assignment]`: that course's assignments in the order added; `[]` for an unknown course.
  - `set_done(assignment_id: str, done: bool) -> bool`: sets `done`; `False` when no such assignment.
  - `walker OpenWork`: spawned on the root, visits the user's courses and reports one `DueItem` for each assignment that is not done (any order).
  - Choose the access modifiers so these are served to logged-in users only.
- `main.jac` imports the server code and exports `def:pub app`. Organise the client over several files (pages and components) as you see fit. Pages:
  - `/login`: inputs with placeholders `Username` and `Password`, buttons `Sign up` (creates the account and logs in) and `Log in`; a failed log-in shows `Login failed`. After either succeeds the app goes to `/`.
  - `/`, `/courses/<course id>` and `/due` require login: visiting them logged out goes to `/login`.
  - A navigation bar on every page with links `Courses` (to `/`) and `Due` (to `/due`), and a `Log out` button when logged in that logs out and goes to `/login`.
  - `/`: a line `N courses`, an input with placeholder `Course name` and a button `Add course` (when the server refuses, show `Course not added`), and each course name as a link to `/courses/<course id>`.
  - `/courses/<course id>`: the course name, a line `N open` (assignments not done), inputs with placeholders `Assignment` and `Due (YYYY-MM-DD)` and a button `Add assignment` (when the server refuses, show `Assignment not added`), and each assignment with its title and due date; an open one has a `Done` button, a done one shows `(done)`. Reloading this page shows the same data.
  - `/due`: a line `N open assignments` and one entry per open assignment across all courses showing its due date, title and the course name in parentheses, e.g. `2026-11-25 Essay (Biology)`.

When you are done, `jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the app at http://localhost:8000 (stop any server you started before you finish).
