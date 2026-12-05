import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        is_loading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        is_loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        is_loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        is_loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        is_loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "2rem", "backgroundColor": "white", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>📚 Study Helper</h1>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Username</label>
            <input
                type="text"
                placeholder="Choose a username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={is_loading}
                style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Password</label>
            <input
                type="password"
                placeholder="At least 8 characters"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={is_loading}
                style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
        </div>
        {error and <div style={{"backgroundColor": "#f8d7da", "color": "#721c24", "padding": "0.75rem", "borderRadius": "4px", "marginBottom": "1rem"}}>
            {error}
        </div>}
        <div style={{"display": "flex", "gap": "1rem"}}>
            <button
                onClick={lambda { signUp(); }}
                disabled={is_loading}
                style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
            >
                {"Loading..." if is_loading else "Sign up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={is_loading}
                style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
            >
                {"Loading..." if is_loading else "Log in"}
            </button>
        </div>
    </div>
}
