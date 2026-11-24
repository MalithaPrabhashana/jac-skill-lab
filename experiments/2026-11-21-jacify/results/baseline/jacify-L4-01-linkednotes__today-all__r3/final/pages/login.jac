import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "", password: str = "", failed: bool = False;

    nav = useNavigate();

    async def do_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            failed = False;
            nav("/notes");
        } else {
            failed = True;
        }
    }

    async def do_signup {
        result: SignupResult | None = None;
        login_ok: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            failed = True;
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            failed = False;
            nav("/notes");
        } else {
            failed = True;
        }
    }

    <div>
        <h1>Linked notes</h1>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: any) { username = e.target.value; }}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: any) { password = e.target.value; }}
        />
        <button onClick={do_login}>Log in</button>
        <button onClick={do_signup}>Sign up</button>
        {(<p>Login failed</p>) if failed else None}
    </div>
}
