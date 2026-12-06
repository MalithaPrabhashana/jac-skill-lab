import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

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

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#f5f5f5"}}>
        <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>📔 My Journal</h1>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button onClick={lambda { isSigningUp = True; signUp(); isSigningUp = False; }} disabled={isSigningUp}
                        style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Sign up
                    </button>
                    <button onClick={lambda { logIn(); }}
                        style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Log in
                    </button>
                </div>
                {error and <p style={{"color": "#d32f2f", "margin": "0.5rem 0"}}>{error}</p>}
            </div>
        </div>
    </div>
}
