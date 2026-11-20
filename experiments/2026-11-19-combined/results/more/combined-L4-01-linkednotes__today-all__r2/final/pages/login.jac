import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handleLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    async def handleSignup -> None {
        signupResult: SignupResult | None = None;
        loginOk: bool = False;
        signupResult = await jacSignup(username, password);
        if not signupResult.success {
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

    <div className="login-page">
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
        <button type="button" onClick={handleLogin}>Log in</button>
        <button type="button" onClick={handleSignup}>Sign up</button>
        {if error { <p>{error}</p> }}
    </div>
}
