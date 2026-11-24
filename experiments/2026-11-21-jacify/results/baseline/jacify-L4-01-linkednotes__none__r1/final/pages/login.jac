import from jaclang.client.client_runtime { jacLogin, jacSignup, navigate }

def:pub page -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    async def doLogin -> None {
        ok = await jacLogin(username, password);
        if ok {
            navigate("/notes");
        } else {
            failed = True;
        }
    }

    async def doSignup -> None {
        result: any = await jacSignup(username, password);
        if result.success and await jacLogin(username, password) {
            navigate("/notes");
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
        {(<p>Login failed</p>) if failed else None}
    </div>
}
