import from "@jac/runtime" { jacLogin, jacSignup, useNavigate, SignupResult }

def:pub LoginPage() -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handleLogin -> None {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    async def handleSignup -> None {
        result: SignupResult | None = None;
        loginOk: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            error = "Login failed";
            return;
        }
        loginOk = await jacLogin(username, password);
        if loginOk {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    <div>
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
        <button type="button" onClick={handleLogin}>Log in</button>
        <button type="button" onClick={handleSignup}>Sign up</button>
        {if error { <p>{error}</p> }}
    </div>
}
