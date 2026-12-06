import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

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

    <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "borderRadius": "8px", "backgroundColor": "#f5f5f5"}}>
        <h2 style={{"textAlign": "center", "marginBottom": "2rem"}}>Bakery Feedback Log</h2>

        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "fontSize": "1rem", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "1.5rem"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.75rem", "fontSize": "1rem", "boxSizing": "border-box"}}/>
        </div>

        {error and <p style={{"color": "#d32f2f", "marginBottom": "1rem"}}>{error}</p>}

        <div style={{"display": "flex", "gap": "1rem"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                Log in
            </button>
        </div>
    </div>
}
