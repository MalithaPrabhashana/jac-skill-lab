import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            failed = False;
            nav("/notes");
        } else {
            failed = True;
        }
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            failed = True;
            return;
        }
        await logIn();
    }

    <div>
        <h1>Linked notes</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input type="password" placeholder="Password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { logIn(); }}>Log in</button>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        {failed and <p>Login failed</p>}
    </div>
}
