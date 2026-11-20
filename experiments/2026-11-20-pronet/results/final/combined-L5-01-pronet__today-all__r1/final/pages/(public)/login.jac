import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handle_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/people");
        } else {
            error = "Login failed";
        }
    }

    async def handle_signup -> None {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        signup_result = await jacSignup(username, password);
        if not signup_result.success {
            error = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            nav("/people");
        } else {
            error = "Login failed";
        }
    }

    <div>
        <h1>Pronet</h1>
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
        <button type="button" onClick={handle_login}>Log in</button>
        <button type="button" onClick={handle_signup}>Sign up</button>
        {if error != "" { <p>{error}</p> }}
    </div>
}
