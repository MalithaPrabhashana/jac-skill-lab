import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error_msg: str = "";

    nav = useNavigate();

    async def handle_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/people");
        } else {
            error_msg = "Login failed";
        }
    }

    async def handle_signup {
        result: SignupResult | None = None;
        login_ok: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            error_msg = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            nav("/people");
        } else {
            error_msg = "Login failed";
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
        <button onClick={handle_login}>Log in</button>
        <button onClick={handle_signup}>Sign up</button>
        {error_msg and <p>{error_msg}</p>}
    </div>
}
