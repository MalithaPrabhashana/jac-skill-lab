import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    nav = useNavigate();

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            failed = False;
            nav("/notes");
        } else {
            failed = True;
        }
    }

    async def doSignup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            failed = True;
            return;
        }
        await doLogin();
    }

    <div>
        <h1>Linked notes</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input type="password" placeholder="Password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { doLogin(); }}>Log in</button>
        <button onClick={lambda { doSignup(); }}>Sign up</button>
        {failed and <p>Login failed</p>}
    </div>
}
