import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center"}}>📝 Keep Notes</h1>
        <div style={{"marginBottom": "20px"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: any) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: any) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
            {error and <p style={{"color": "red", "fontSize": "14px"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Sign up</button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Log in</button>
            </div>
        </div>
        <p style={{"fontSize": "12px", "color": "#666", "textAlign": "center"}}>Password must be 8+ characters</p>
    </div>
}
