# Area: webapp

How an agent builds a full-stack Jac web app on jac 0.39.2: server walkers and functions as the
app's API, data persisted on the graph, per-user data and login, client components with state,
events and forms, routing between pages, and the client calling the server.

Projects are `kind = "web-app"` (`jac.toml` given in the starter; npm packages pre-installed, no
network, no new packages). Grading checks every `.jac` file (`check_whole_program`), then
`jac build` (bundles the client), then UI checks in a headless browser against `jac run main.jac`
(client on port 8000), then hidden `jac test` tests that spawn the server walkers or call the
server functions the prompt names.

## Sub-topics (coverage map)

| Id | Sub-topic | What it covers |
|---|---|---|
| S1 | Layout + entry | `main.jac` imports the server modules and exports `def:pub app`; which code goes in which file; `jac build`, `jac run main.jac` serving the app |
| S2 | Server API | `walker:pub` / `def:pub` endpoints, `has` fields as inputs, `report` and `reports`, typed returns of nodes/objs, walker vs function |
| S3 | Graph persistence | nodes attached to `root` persist; query `[root -->][?:T]`, edges between nodes, update fields, delete nodes, ids (`jid`) |
| S4 | Per-user data + auth | `:protect` endpoints run on the caller's own root; client `jacSignup` / `jacLogin` / `jacLogout` / `jacIsLoggedIn`; protected pages |
| S5 | Components + state | `def:pub` components returning JSX, `has` state, props, lists with keys, conditional rendering, effects (`can with entry`) |
| S6 | Events + forms | `onChange` / `onClick` / `onSubmit` handlers, lambdas, controlled inputs, `preventDefault`, validation messages |
| S7 | Routing | file-based `pages/` routes, `layout.jac` with `<Outlet/>`, `Link`, route params (`useParams`), navigation after an action |
| S8 | Client calls server | importing server walkers/functions into client code, `await`, `root spawn W(...)` and `.reports`, hydrated typed results, refresh after a write |

## Levels

| Level | Size of a good solution (`.jac` files; `jac.toml` given) | Shape for this area |
|---|---|---|
| L1 | under 80 lines, 1 to 2 files | one server endpoint or two plus one component; one page |
| L2 | 80 to 200 lines, 3 to 5 files | a small CRUD app: server module, two or three components, forms; maybe login or two routes |
| L3 | 200 to 400 lines, 6 or more files | several pages with routing, login and per-user data, several components and server modules |
