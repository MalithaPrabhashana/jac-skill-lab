"""Todo App - Client-Side UI."""

import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

import from .components.AuthForm { AuthForm }
import from .components.TodoItem { TodoItem }

import from .server.todos { Todo, ListTodos, AddTodo, ToggleTodo, DeleteTodo }

def:pub app -> JsxElement {
    has checkingAuth: bool = True,
        isLoggedIn: bool = False,
        isSignup: bool = False,
        authUsername: str = "",
        authPassword: str = "",
        authError: str = "",
        authLoading: bool = False,
        todos: list[Todo] = [],
        newTitle: str = "",
        titleError: str = "",
        filter: str = "all";

    # Check for an existing session once, when the component first mounts.
    can with entry {
        checkAuth();
    }

    async def checkAuth -> None;
    async def loadTodos -> None;
    async def addTodo(e: FormEvent) -> None;
    async def toggleTodo(id: str) -> None;
    async def deleteTodo(id: str) -> None;
    async def handleLogin -> None;
    async def handleSignup -> None;
    def handleLogout -> None;
    async def handleAuthSubmit(e: FormEvent) -> None;

    if checkingAuth {
        return
            <div
                style={{
                    "textAlign": "center",
                    "marginTop": "4rem",
                    "fontFamily": "system-ui, -apple-system, sans-serif",
                    "color": "#666"
                }}
            >
                Loading...
            </div>;
    }

    if not isLoggedIn {
        return
            <AuthForm
                isSignup={isSignup}
                username={authUsername}
                password={authPassword}
                error={authError}
                loading={authLoading}
                onUsernameChange={lambda (e: ChangeEvent) {
                    authUsername = e.target.value;
                }}
                onPasswordChange={lambda (e: ChangeEvent) {
                    authPassword = e.target.value;
                }}
                onSubmit={handleAuthSubmit}
                onToggleMode={lambda {
                    isSignup = not isSignup;
                    authError = "";
                }}
            />;
    }

    visible = [
        t
        for t in todos
        if filter == "all"
        or (filter == "active" and not t.done)
        or (filter == "done" and t.done)
    ];
    remaining = len([t for t in todos if not t.done]);

    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
            "color": "#1a1a2e"
        }}
    >
        <div
            style={{
                "display": "flex",
                "justifyContent": "space-between",
                "alignItems": "center",
                "marginBottom": "1rem"
            }}
        >
            <h1 style={{"margin": "0"}}>My To-Dos</h1>
            <button
                onClick={handleLogout}
                style={{
                    "padding": "0.4rem 0.9rem",
                    "backgroundColor": "#f8f9fa",
                    "color": "#666",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                Log Out
            </button>
        </div>

        <form
            onSubmit={addTodo}
            style={{"display": "flex", "gap": "0.5rem", "marginBottom": "0.5rem"}}
        >
            <input
                type="text"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) {
                    newTitle = e.target.value;
                    titleError = "";
                }}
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
        {(
            <p style={{"color": "#c00", "fontSize": "0.9rem", "margin": "0 0 1rem"}}>
                {titleError}
            </p>
        )
            if titleError
            else None}

        <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "0.75rem"}}>
            <button
                onClick={lambda { filter = "all"; }}
                style={{
                    "padding": "0.35rem 0.9rem",
                    "cursor": "pointer",
                    "backgroundColor": ("#4CAF50" if filter == "all" else "transparent"),
                    "color": ("white" if filter == "all" else "#333"),
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            >
                All
            </button>
            <button
                onClick={lambda { filter = "active"; }}
                style={{
                    "padding": "0.35rem 0.9rem",
                    "cursor": "pointer",
                    "backgroundColor": (
                        "#4CAF50" if filter == "active" else "transparent"
                    ),
                    "color": ("white" if filter == "active" else "#333"),
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            >
                Active
            </button>
            <button
                onClick={lambda { filter = "done"; }}
                style={{
                    "padding": "0.35rem 0.9rem",
                    "cursor": "pointer",
                    "backgroundColor": (
                        "#4CAF50" if filter == "done" else "transparent"
                    ),
                    "color": ("white" if filter == "done" else "#333"),
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            >
                Done
            </button>
        </div>

        <p style={{"color": "#666", "fontSize": "0.9rem"}}>{remaining} left</p>

        <div>
            {[
                <TodoItem
                    key={t.id}
                    todo={t}
                    onToggle={toggleTodo}
                    onDelete={deleteTodo}
                />
                for t in visible
            ]}
        </div>
    </div>
}
