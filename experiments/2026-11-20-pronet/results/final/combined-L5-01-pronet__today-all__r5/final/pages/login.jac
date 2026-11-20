import from "@jac/runtime" { jacLogin, jacSignup, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handleLogin -> None {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/people");
    }

    async def handleSignup -> None {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        signup_result = await jacSignup(username, password);
        if not signup_result.success {
            error = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if not login_ok {
            error = "Login failed";
            return;
        }
        nav("/people");
    }

    <div>
        <input
            type="text"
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
        <button onClick={handleLogin}>Log in</button>
        <button onClick={handleSignup}>Sign up</button>
        {if error {
            <p>{error}</p>
        }}
    </div>
}
