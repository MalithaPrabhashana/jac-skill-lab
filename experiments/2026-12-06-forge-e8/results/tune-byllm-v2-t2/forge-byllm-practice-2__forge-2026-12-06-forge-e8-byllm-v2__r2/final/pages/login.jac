import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"}}>
        <h2>Message Triage Manager</h2>
        <p>Analyze guest messages and keep organized logs</p>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "8px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "8px"}}/>
            <button onClick={lambda { signUp(); }} style={{"padding": "10px", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "10px", "cursor": "pointer"}}>Log in</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
