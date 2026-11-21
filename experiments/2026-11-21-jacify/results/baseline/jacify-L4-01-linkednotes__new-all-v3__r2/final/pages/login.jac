import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    nav = useNavigate();

    async def go(action: str) {
        ok: bool = False;
        if action == "signup" {
            res: SignupResult | None = None;
            res = await jacSignup(username, password);
            ok = res is not None and res.success;
            if ok {
                ok = await jacLogin(username, password);
            }
        } else {
            ok = await jacLogin(username, password);
        }
        if ok {
            nav("/notes");
        } else {
            failed = True;
        }
    }

    <div>
        <h1>Linked notes</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input type="password" placeholder="Password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { go("login"); }}>Log in</button>
        <button onClick={lambda { go("signup"); }}>Sign up</button>
        {failed and <p>Login failed</p>}
    </div>
}
