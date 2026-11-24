import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>StudyStream</h1>
        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "marginBottom": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            {error and <p style={{"color": "#d32f2f", "marginBottom": "1rem"}}>{error}</p>}
        </div>
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "0.75rem", "cursor": "pointer", "backgroundColor": "#1976d2", "color": "white", "border": "none", "borderRadius": "4px", "fontWeight": "bold"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "0.75rem", "cursor": "pointer", "backgroundColor": "#388e3c", "color": "white", "border": "none", "borderRadius": "4px", "fontWeight": "bold"}}>Log in</button>
        </div>
    </div>
}
