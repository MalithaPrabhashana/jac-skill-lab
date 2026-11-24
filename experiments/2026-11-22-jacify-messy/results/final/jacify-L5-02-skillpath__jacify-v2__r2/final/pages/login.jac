import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        nav("/topics");
    }

    async def doSignup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await doLogin();
    }

    <div>
        <h1>Sign in</h1>
        <input value={username} placeholder="Username"
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input type="password" value={password} placeholder="Password"
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { doLogin(); }}>Log in</button>
        <button onClick={lambda { doSignup(); }}>Sign up</button>
        {error and <p>{error}</p>}
    </div>
}
