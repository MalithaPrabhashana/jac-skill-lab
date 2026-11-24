"""Sign up or log in."""

import from "@jac/runtime" { jacSignup, jacLogin, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    nav = useNavigate();

    async def doLogin {
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            failed = True;
        }
    }

    async def doSignup {
        result = await jacSignup(username, password);
        if result.success {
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
        {<p>Login failed</p> if failed else None}
    </div>
}
