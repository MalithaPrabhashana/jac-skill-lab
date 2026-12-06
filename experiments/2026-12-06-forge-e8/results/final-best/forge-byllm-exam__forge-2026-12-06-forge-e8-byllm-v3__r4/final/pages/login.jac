import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate, ChangeEvent }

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
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "system-ui"}}>
        <h1>Customer Feedback Analyzer</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "marginBottom": "10px", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "marginBottom": "10px", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
        </div>
        <button onClick={lambda { signUp(); }} style={{"marginRight": "10px", "padding": "8px 16px", "cursor": "pointer"}}>Sign up</button>
        <button onClick={lambda { logIn(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Log in</button>
        {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
    </div>
}
