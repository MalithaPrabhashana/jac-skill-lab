import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, useNavigate, SignupResult }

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
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "100px auto", "padding": "32px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h2 style={{"marginBottom": "24px"}}>Team Inbox</h2>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "12px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        <input placeholder="Password (8+ chars)" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        <button onClick={lambda { signUp(); }}
            style={{"width": "48%", "padding": "10px", "marginRight": "4%", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
            Sign up
        </button>
        <button onClick={lambda { logIn(); }}
            style={{"width": "48%", "padding": "10px", "cursor": "pointer", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px"}}>
            Log in
        </button>
        {error and <p style={{"color": "red", "marginTop": "12px"}}>{error}</p>}
    </div>
}
