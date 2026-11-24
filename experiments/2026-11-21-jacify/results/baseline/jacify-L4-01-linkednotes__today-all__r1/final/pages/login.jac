"""Sign up or log in."""

import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }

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

    async def doSignup -> None {
        result: SignupResult | None = None;
        ok: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            failed = True;
            return;
        }
        ok = await jacLogin(username, password);
        if ok {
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
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <button onClick={doLogin}>Log in</button>
        <button onClick={doSignup}>Sign up</button>
        {failed and <p>Login failed</p>}
    </div>
}
