import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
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
            error = "Please fill in all fields";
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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1 style={{"textAlign": "center"}}>📚 Study Helper</h1>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "30px", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <div style={{"marginBottom": "15px"}}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "14px", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "20px"}}>
                <input
                    placeholder="Password (8+ chars)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "14px", "boxSizing": "border-box"}}
                />
            </div>
            {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}
                >Sign up</button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}
                >Log in</button>
            </div>
        </div>
    </div>
}
