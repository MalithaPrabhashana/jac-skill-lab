import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1>Team Inbox</h1>
        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "0.5rem"}}>Sign up</button>
            <button onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "0.5rem"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red", "marginTop": "1rem"}}>{error}</p>}
    </div>
}
