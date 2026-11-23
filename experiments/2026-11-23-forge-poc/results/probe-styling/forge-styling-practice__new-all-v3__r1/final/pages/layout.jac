import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        darkMode: bool = False;

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    def toggle_dark_mode {
        darkMode = not darkMode;
        if darkMode {
            globalThis.localStorage.setItem("darkMode", "true");
            globalThis.document.documentElement.classList.add("dark");
        } else {
            globalThis.localStorage.setItem("darkMode", "false");
            globalThis.document.documentElement.classList.remove("dark");
        }
    }

    <html>
        <head>
            <style>{"""
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html { --bg: white; --text: #333; --border: #ddd; --hover: #f0f0f0; }
                html.dark { --bg: #1a1a1a; --text: #fff; --border: #444; --hover: #2a2a2a; }
                body { background: var(--bg); color: var(--text); font-family: -apple-system, sans-serif; transition: background 0.2s, color 0.2s; }
                nav {
                    background: var(--bg);
                    border-bottom: 1px solid var(--border);
                    padding: 1rem;
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                }
                nav a { color: var(--text); text-decoration: none; margin-right: 1rem; }
                nav a:hover { text-decoration: underline; }
                nav button { padding: 0.5rem 1rem; background: var(--border); border: none; color: var(--text); cursor: pointer; border-radius: 4px; }
                nav button:hover { background: var(--hover); }
                main { padding: 2rem; max-width: 600px; margin: 0 auto; }
                h1 { margin-bottom: 1rem; }
                form { margin-bottom: 2rem; }
                input, button { padding: 0.5rem; border: 1px solid var(--border); background: var(--bg); color: var(--text); }
                input { width: 100%; margin-bottom: 0.5rem; border-radius: 4px; }
                button { cursor: pointer; border-radius: 4px; }
                button:hover { background: var(--hover); }
                button.danger { background: #ff6b6b; color: white; }
                button.danger:hover { background: #ff5252; }
                .task-list { list-style: none; }
                .task-item {
                    display: flex;
                    align-items: center;
                    padding: 1rem;
                    border: 1px solid var(--border);
                    border-radius: 4px;
                    margin-bottom: 0.5rem;
                    background: var(--hover);
                    gap: 1rem;
                }
                .task-item.completed label { text-decoration: line-through; opacity: 0.6; }
                .task-item label { flex: 1; cursor: pointer; display: flex; align-items: center; gap: 0.5rem; }
                .task-item input[type="checkbox"] { cursor: pointer; }
                .task-item button { padding: 0.5rem 1rem; }
                .error { color: #ff6b6b; margin: 1rem 0; }
                .filter-buttons { display: flex; gap: 0.5rem; margin-bottom: 1rem; }
                .filter-buttons button.active { background: #4a9eff; color: white; }
                .empty-state { text-align: center; color: #999; padding: 2rem; }
                .modal-overlay { position: fixed; top: 0; left: 0; right: 0; bottom: 0; background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; }
                .modal-content { background: var(--bg); padding: 2rem; border-radius: 8px; text-align: center; }
                .modal-buttons { display: flex; gap: 1rem; justify-content: center; margin-top: 1rem; }
            """}</style>
        </head>
        <body>
            {loggedIn and <nav>
                <div>
                    <Link to="/">Tasks</Link>
                </div>
                <div>
                    <button onClick={lambda { toggle_dark_mode(); }}>
                        {(darkMode and "☀️ Light") or "🌙 Dark"}
                    </button>
                    <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
                </div>
            </nav>}
            <main>
                <Outlet/>
            </main>
        </body>
    </html>
}
