import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1 style={{"textAlign": "center"}}>Study Helper</h1>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px"}}>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <input type="password" placeholder="Password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
                    Log in
                </button>
            </div>
            {error and <p style={{"color": "#dc3545", "marginTop": "10px", "textAlign": "center"}}>{error}</p>}
        </div>
    </div>
}
