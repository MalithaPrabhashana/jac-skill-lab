import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Password needs 8+ characters and shouldn't be too common.";
            return;
        }
        await logIn();
    }

    <div>
        <h1>Linked Notes</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <div>
            <button onClick={lambda { logIn(); }}>Log in</button>
            <button onClick={lambda { signUp(); }}>Sign up</button>
        </div>
        {error and <p>{error}</p>}
    </div>
}
