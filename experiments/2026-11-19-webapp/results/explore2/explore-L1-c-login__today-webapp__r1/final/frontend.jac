"""login - Client-Side UI."""

import from "@jac/runtime" { SignupResult, jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

import from .endpoints { get_visits, add_visit }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        username: str = "",
        password: str = "",
        error: str = "",
        visits: int = 0;

    can with entry {
        if loggedIn {
            loadVisits();
        }
    }

    async def loadVisits -> None;
    async def handleSignup -> None;
    async def handleLogin -> None;
    def handleLogout -> None;
    async def handleVisit -> None;

    if loggedIn {
        return
            <div
                style={{
                    "maxWidth": "400px",
                    "margin": "4rem auto",
                    "padding": "2rem",
                    "fontFamily": "system-ui, -apple-system, sans-serif",
                    "textAlign": "center"
                }}
            >
                <h1>Welcome back</h1>
                <p style={{"fontSize": "1.1rem", "color": "#333"}}>
                    Visits: {visits}
                </p>
                <button
                    onClick={handleVisit}
                    style={{
                        "padding": "0.6rem 1.2rem",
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
                        "padding": "0.6rem 1.2rem",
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

    <div
        style={{
            "maxWidth": "320px",
            "margin": "4rem auto",
            "padding": "2rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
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
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button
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
        {(<p style={{"color": "#c62828"}}>{error}</p>) if error else None}
    </div>
}
