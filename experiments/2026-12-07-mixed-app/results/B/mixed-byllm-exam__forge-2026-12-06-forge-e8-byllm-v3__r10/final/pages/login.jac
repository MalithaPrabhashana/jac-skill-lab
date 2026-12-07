import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "2rem", "backgroundColor": "white", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>Team Inbox</h1>
        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username} onChange={lambda (e: ChangeEvent) {
                username = e.target.value;
                error = "";
            }} style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
        </div>
        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Password" type="password" value={password} onChange={lambda (e: ChangeEvent) {
                password = e.target.value;
                error = "";
            }} style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
        </div>
        {error and <p style={{"color": "#e74c3c", "marginBottom": "1rem"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": 1, "padding": "0.75rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": 1, "padding": "0.75rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Log in</button>
        </div>
    </div>
}
