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

    <div style={{"maxWidth": "300px", "margin": "50px auto"}}>
        <h2>Journal Login</h2>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": 1, "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": 1, "padding": "10px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
