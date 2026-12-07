import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "0 1rem"}}>
        <h1>Feedback Log</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "0.5rem"}}>Username</label>
                <input
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "boxSizing": "border-box"}}
                />
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "0.5rem"}}>Password</label>
                <input
                    placeholder="Enter password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "boxSizing": "border-box"}}
                />
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "1rem"}}>
                <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "0.75rem"}}>Sign up</button>
                <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "0.75rem"}}>Log in</button>
            </div>
        </div>
    </div>
}
