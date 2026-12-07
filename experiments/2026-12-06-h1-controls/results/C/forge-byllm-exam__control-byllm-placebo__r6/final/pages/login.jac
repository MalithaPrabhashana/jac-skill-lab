import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate, ChangeEvent }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"minHeight": "100vh", "display": "flex", "alignItems": "center", "justifyContent": "center", "fontFamily": "system-ui, sans-serif", "backgroundColor": "#fafaf8"}}>
        <div style={{"maxWidth": "400px", "width": "100%", "padding": "2rem", "backgroundColor": "white", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
            <h1 style={{"margin": "0 0 2rem 0", "fontSize": "1.5rem", "textAlign": "center"}}>Feedback Log</h1>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.95rem", "color": "#333"}}>Username</label>
                <input
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.95rem", "color": "#333"}}>Password</label>
                <input
                    placeholder="At least 8 characters"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>

            {error and <p style={{"color": "#d32f2f", "marginBottom": "1rem", "fontSize": "0.95rem"}}>{error}</p>}

            <div style={{"display": "flex", "gap": "0.75rem"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.95rem", "fontWeight": "500"}}>
                    {"Working..." if loading else "Sign up"}
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#1976D2", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.95rem", "fontWeight": "500"}}>
                    {"Working..." if loading else "Log in"}
                </button>
            </div>
        </div>
    </div>
}
