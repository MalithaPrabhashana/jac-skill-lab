import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        busy: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Invalid username or password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def logIn {
        if busy { return; }
        busy = True;
        await doLogin();
        busy = False;
    }

    async def signUp {
        if busy { return; }
        busy = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            busy = False;
            error = "Sign up failed. Use a username that isn't taken and a password of 8+ characters.";
            return;
        }
        await doLogin();
        busy = False;
    }

    <div style={{maxWidth: "360px", margin: "80px auto", fontFamily: "sans-serif"}}>
        <h1>Linked Notes</h1>
        <div style={{display: "flex", flexDirection: "column", gap: "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <div style={{display: "flex", gap: "8px"}}>
                <button onClick={lambda { logIn(); }} disabled={busy}>Log in</button>
                <button onClick={lambda { signUp(); }} disabled={busy}>Sign up</button>
            </div>
            {error and <p style={{color: "crimson"}}>{error}</p>}
        </div>
    </div>
}
