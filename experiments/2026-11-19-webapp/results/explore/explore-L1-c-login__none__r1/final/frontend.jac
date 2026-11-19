"""login - Client-Side UI."""

import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

import from endpoints { Counter, GetVisits, IncrementVisits }

def:pub app -> JsxElement {
    has isLoggedIn: bool = False,
        username: str = "",
        password: str = "",
        error: str = "",
        visits: int = 0;

    # Check once, when the component first mounts, whether a session already
    # exists (e.g. from a previous visit), and load that user's count if so.
    can with entry {
        loggedIn = jacIsLoggedIn();
        isLoggedIn = loggedIn;
        if loggedIn {
            loadVisits();
        }
    }

    async def loadVisits -> None;
    async def handleSignup -> None;
    async def handleLogin -> None;
    def handleLogout -> None;
    async def handleVisit -> None;

    if isLoggedIn {
        return
            <div
                style={{
                    "maxWidth": "400px",
                    "margin": "4rem auto",
                    "padding": "2rem",
                    "fontFamily": "system-ui, -apple-system, sans-serif",
                    "textAlign": "center",
                    "color": "#1a1a2e"
                }}
            >
                <h1>Welcome back</h1>
                <p style={{"fontSize": "1.1rem"}}>Visits: {visits}</p>
                <button
                    onClick={handleVisit}
                    style={{
                        "padding": "0.6rem 1.5rem",
                        "marginRight": "0.5rem",
                        "backgroundColor": "#4CAF50",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "6px",
                        "cursor": "pointer"
                    }}
                >
                    Visit
                </button>
                <button
                    onClick={handleLogout}
                    style={{
                        "padding": "0.6rem 1.5rem",
                        "backgroundColor": "#f8f9fa",
                        "color": "#666",
                        "border": "1px solid #ddd",
                        "borderRadius": "6px",
                        "cursor": "pointer"
                    }}
                >
                    Log out
                </button>
            </div>;
    }

    return
        <div
            style={{
                "maxWidth": "400px",
                "margin": "4rem auto",
                "padding": "2rem",
                "fontFamily": "system-ui, -apple-system, sans-serif"
            }}
        >
            <h1 style={{"textAlign": "center", "color": "#1a1a2e"}}>login</h1>
            <form
                onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}
                style={{
                    "display": "flex",
                    "flexDirection": "column",
                    "gap": "0.75rem"
                }}
            >
                <input
                    type="text"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    placeholder="Username"
                    style={{
                        "padding": "0.6rem",
                        "border": "1px solid #ddd",
                        "borderRadius": "6px"
                    }}
                />
                <input
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    placeholder="Password"
                    style={{
                        "padding": "0.6rem",
                        "border": "1px solid #ddd",
                        "borderRadius": "6px"
                    }}
                />
                {(<p style={{"color": "#c00", "margin": "0"}}>{error}</p>) if error else None}
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button
                        type="button"
                        onClick={handleSignup}
                        style={{
                            "flex": "1",
                            "padding": "0.6rem",
                            "backgroundColor": "#2196F3",
                            "color": "white",
                            "border": "none",
                            "borderRadius": "6px",
                            "cursor": "pointer"
                        }}
                    >
                        Sign up
                    </button>
                    <button
                        type="button"
                        onClick={handleLogin}
                        style={{
                            "flex": "1",
                            "padding": "0.6rem",
                            "backgroundColor": "#4CAF50",
                            "color": "white",
                            "border": "none",
                            "borderRadius": "6px",
                            "cursor": "pointer"
                        }}
                    >
                        Log in
                    </button>
                </div>
            </form>
        </div>;
}
