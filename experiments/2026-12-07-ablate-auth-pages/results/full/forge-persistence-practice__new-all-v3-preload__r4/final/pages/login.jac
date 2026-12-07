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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ccc", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "1.5rem"}}>Notes App</h1>

        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Log in</button>
        </div>

        {error and <p style={{"color": "#dc3545", "textAlign": "center", "marginTop": "1rem"}}>{error}</p>}
    </div>
}
