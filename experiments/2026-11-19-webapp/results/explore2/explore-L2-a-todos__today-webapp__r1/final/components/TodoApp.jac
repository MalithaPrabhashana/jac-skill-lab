"""todos - The signed-in user's to-do list."""

import from server { Todo, list_todos, add_todo, toggle_todo, delete_todo }

def:pub TodoApp(onLogout: any) -> JsxElement {
    has todos: list[Todo] = [],
        newTitle: str = "",
        titleError: str = "",
        activeFilter: str = "all";

    can with entry {
        loadTodos();
    }

    async def loadTodos {
        todos = await list_todos();
    }

    async def handleAdd(e: FormEvent) -> None {
        e.preventDefault();
        clean = newTitle.strip();
        if not clean {
            titleError = "Title is required";
            return;
        }

        titleError = "";
        result: Todo | None = None;
        result = await add_todo(clean);
        if result is not None {
            todos = todos + [result];
            newTitle = "";
        }
    }

    async def handleToggle(id: str) {
        result: Todo | None = None;
        result = await toggle_todo(id);
        if result is not None {
            todos = [result if jid(t) == id else t for t in todos];
        }
    }

    async def handleDelete(id: str) {
        ok: bool = False;
        ok = await delete_todo(id);
        if ok {
            todos = [t for t in todos if jid(t) != id];
        }
    }

    def setFilter(f: str) {
        activeFilter = f;
    }

    def visibleTodos -> list[Todo] {
        if activeFilter == "active" {
            return [t for t in todos if not t.done];
        }
        if activeFilter == "done" {
            return [t for t in todos if t.done];
        }
        return todos;
    }

    def remainingCount -> int {
        return len([t for t in todos if not t.done]);
    }

    def filterButtonStyle(name: str) -> dict[str, str] {
        base = {
            "padding": "0.4rem 0.9rem",
            "border": "1px solid #ddd",
            "borderRadius": "6px",
            "cursor": "pointer",
            "backgroundColor": "white",
            "color": "#1a1a2e"
        };
        if activeFilter == name {
            base["backgroundColor"] = "#4CAF50";
            base["color"] = "white";
            base["border"] = "1px solid #4CAF50";
        }
        return base;
    }

    <div>
        <div
            style={{
                "display": "flex",
                "justifyContent": "space-between",
                "alignItems": "center",
                "marginBottom": "1rem"
            }}
        >
            <h1 style={{"margin": "0"}}>To-Dos</h1>
            <button
                onClick={onLogout}
                style={{
                    "background": "none",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px",
                    "padding": "0.4rem 0.8rem",
                    "cursor": "pointer"
                }}
            >
                Log out
            </button>
        </div>

        <form
            onSubmit={handleAdd}
            style={{"display": "flex", "gap": "0.5rem", "marginBottom": "0.5rem"}}
        >
            <input
                type="text"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                placeholder="What needs doing?"
                style={{
                    "flex": "1",
                    "padding": "0.6rem",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            />
            <button
                type="submit"
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                Add
            </button>
        </form>

        {[
            <p style={{"color": "#c0392b", "marginTop": "0"}}>{titleError}</p>
        ] if titleError else []}

        <div
            style={{
                "display": "flex",
                "gap": "0.5rem",
                "margin": "1rem 0",
                "alignItems": "center",
                "justifyContent": "space-between"
            }}
        >
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <button
                    onClick={lambda () { setFilter("all"); }}
                    style={filterButtonStyle("all")}
                >
                    All
                </button>
                <button
                    onClick={lambda () { setFilter("active"); }}
                    style={filterButtonStyle("active")}
                >
                    Active
                </button>
                <button
                    onClick={lambda () { setFilter("done"); }}
                    style={filterButtonStyle("done")}
                >
                    Done
                </button>
            </div>
            <span style={{"color": "#666"}}>{remainingCount()} left</span>
        </div>

        <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
            {[
                <li
                    key={jid(t)}
                    style={{
                        "display": "flex",
                        "alignItems": "center",
                        "gap": "0.6rem",
                        "padding": "0.6rem",
                        "marginBottom": "0.4rem",
                        "backgroundColor": "#f8f9fa",
                        "border": "1px solid #e9ecef",
                        "borderRadius": "8px"
                    }}
                >
                    <input
                        type="checkbox"
                        checked={t.done}
                        onChange={lambda (_e: ChangeEvent) { handleToggle(jid(t)); }}
                    />
                    <span
                        style={{
                            "flex": "1",
                            "textDecoration": "line-through" if t.done else "none",
                            "color": "#888" if t.done else "#1a1a2e"
                        }}
                    >
                        {t.title}
                    </span>
                    <button
                        onClick={lambda () { handleDelete(jid(t)); }}
                        style={{
                            "background": "none",
                            "border": "1px solid #e74c3c",
                            "color": "#e74c3c",
                            "borderRadius": "6px",
                            "padding": "0.3rem 0.6rem",
                            "cursor": "pointer"
                        }}
                    >
                        Delete
                    </button>
                </li>
                for t in visibleTodos()
            ]}
        </ul>
    </div>
}
