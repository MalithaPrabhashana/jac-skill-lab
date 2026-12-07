import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h2>Team Inbox</h2>
        <div style={{"marginBottom": "1rem"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "0.5rem", "marginBottom": "1rem", "boxSizing": "border-box"}}/>
            <button onClick={lambda { signUp(); }}
                style={{"marginRight": "0.5rem", "padding": "0.5rem 1rem", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }}
                style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
