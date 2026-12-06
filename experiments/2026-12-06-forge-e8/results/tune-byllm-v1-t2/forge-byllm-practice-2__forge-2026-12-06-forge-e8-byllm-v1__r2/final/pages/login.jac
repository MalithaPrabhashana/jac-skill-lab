import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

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
        if not username or not password {
            error = "Username and password required";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = res.error if res else "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "backgroundColor": "#f8f9fa", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h2 style={{"marginTop": "0"}}>Guest Message Triage</h2>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Username</label>
                <input
                    type="text"
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Password</label>
                <input
                    type="password"
                    placeholder="Enter password (min 8 chars)"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}
                />
            </div>
            {error and <p style={{"color": "#e74c3c", "marginBottom": "1rem"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <button
                    type="button"
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                >
                    Sign up
                </button>
                <button
                    type="button"
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                >
                    Log in
                </button>
            </div>
        </form>
    </div>
}
