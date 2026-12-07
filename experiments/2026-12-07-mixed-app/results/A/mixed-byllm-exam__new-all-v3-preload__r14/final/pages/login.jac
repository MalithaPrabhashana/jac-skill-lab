import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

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
            error = "Sign up failed. Use 8+ characters, avoid common passwords.";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>📬 Team Inbox</h1>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem"}}>Username</label>
            <input
                placeholder="Enter username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem"}}>Password</label>
            <input
                placeholder="Enter password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "#d32f2f", "marginBottom": "1rem"}}>{error}</p>}
        <button
            onClick={lambda { signUp(); }}
            style={{"width": "100%", "padding": "0.75rem", "marginBottom": "0.5rem", "background": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
        >
            Sign up
        </button>
        <button
            onClick={lambda { logIn(); }}
            style={{"width": "100%", "padding": "0.75rem", "background": "#2196f3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
        >
            Log in
        </button>
    </div>
}
