import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handleLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/people");
        } else {
            error = "Login failed";
        }
    }

    async def handleSignup {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        signup_result = await jacSignup(username, password);
        if not signup_result.success {
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            nav("/people");
        }
    }

    <div>
        <form>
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
        </form>
        {if error { <p>{error}</p> }}
    </div>
}
