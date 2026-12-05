import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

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

    <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "backgroundColor": "white", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>Recipe Box</h1>

        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Username</label>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "1.5rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Password</label>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"display": "flex", "gap": "1rem", "marginBottom": "1rem"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Log in</button>
        </div>

        {error and <p style={{"color": "#ff6b6b", "textAlign": "center"}}>{error}</p>}
    </div>
}
