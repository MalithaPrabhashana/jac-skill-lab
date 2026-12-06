import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    if jacIsLoggedIn() {
        nav("/");
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>🗺️ Trip Planner</h1>
        <p style={{"textAlign": "center", "color": "#666"}}>Create and manage your travel routes</p>

        <div style={{"marginBottom": "1rem"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
            />
        </div>

        <div style={{"marginBottom": "1rem"}}>
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
            />
        </div>

        <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
            <button
                onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                Sign up
            </button>
            <button
                onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "0.5rem", "cursor": "pointer"}}
            >
                Log in
            </button>
        </div>

        {error and <p style={{"color": "red", "textAlign": "center"}}>{error}</p>}
    </div>
}
