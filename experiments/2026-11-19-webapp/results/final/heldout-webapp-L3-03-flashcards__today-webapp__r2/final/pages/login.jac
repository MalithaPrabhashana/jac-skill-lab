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
            nav("/decks");
        } else {
            error = "Login failed";
        }
    }

    async def handleSignup {
        signupResult: SignupResult | None = None;
        loginOk: bool = False;
        signupResult = await jacSignup(username, password);
        if not signupResult.success {
            error = signupResult.error or "Sign up failed";
            return;
        }
        loginOk = await jacLogin(username, password);
        if loginOk {
            nav("/decks");
        } else {
            error = "Login failed";
        }
    }

    return <div>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: any) { username = e.target.value; }}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: any) { password = e.target.value; }}
        />
        <button type="button" onClick={handleLogin}>Log in</button>
        <button type="button" onClick={handleSignup}>Sign up</button>
        <p>{error}</p>
    </div>;
}
