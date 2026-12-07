import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "100px auto"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>📝 Notes App</h1>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "30px", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "20px"}}>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}/>
            </div>
            {error and <p style={{"color": "red", "marginBottom": "15px", "fontSize": "14px"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { signUp(); }} style={{"flex": 1, "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Sign up</button>
                <button onClick={lambda { logIn(); }} style={{"flex": 1, "padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Log in</button>
            </div>
            <p style={{"fontSize": "12px", "color": "#666", "marginTop": "15px"}}>Passwords need 8+ characters and must not be common.</p>
        </div>
    </div>
}
