import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() { nav("/"); }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed (password needs 8+ characters and shouldn't be common)";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "320px", "margin": "80px auto", "fontFamily": "sans-serif"}}>
        <h2>ProNet</h2>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <div style={{"display": "flex", "gap": "8px"}}>
                <button onClick={lambda { logIn(); }}>Log in</button>
                <button onClick={lambda { signUp(); }}>Sign up</button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
