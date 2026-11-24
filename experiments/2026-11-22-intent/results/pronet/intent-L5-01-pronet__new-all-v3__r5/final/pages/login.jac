import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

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
            error = "Login failed. Check your username and password.";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Use 8+ characters and a less common password.";
            return;
        }
        await logIn();
    }

    <div className="auth-page">
        <h1>ProNet</h1>
        <p>Your personal professional network.</p>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <div className="auth-actions">
            <button type="button" onClick={lambda { signUp(); }}>Sign up</button>
            <button type="button" onClick={lambda { logIn(); }}>Log in</button>
        </div>
        {error and <p className="error">{error}</p>}
    </div>
}
