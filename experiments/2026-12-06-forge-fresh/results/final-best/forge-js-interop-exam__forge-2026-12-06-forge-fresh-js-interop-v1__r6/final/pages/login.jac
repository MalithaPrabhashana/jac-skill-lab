import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "300px"}}>
        <h1>Journal</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username} type="text"
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} style={{"marginRight": "10px", "padding": "8px 16px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "8px 16px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <p style={{"fontSize": "0.9em", "color": "#666"}}>Password must be 8+ characters</p>
    </div>
}
