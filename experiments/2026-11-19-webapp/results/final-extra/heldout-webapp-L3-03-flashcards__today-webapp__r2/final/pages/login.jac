import from "@jac/runtime" { SignupResult, jacLogin, jacSignup, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def handle_login(e: MouseEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            error = "";
            nav("/decks");
        } else {
            error = "Login failed";
        }
    }

    async def handle_signup(e: MouseEvent) -> None {
        e.preventDefault();
        result: SignupResult | None = None;
        login_ok: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            error = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            error = "";
            nav("/decks");
        } else {
            error = "Login failed";
        }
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
        <button type="button" onClick={handle_login}>Log in</button>
        <button type="button" onClick={handle_signup}>Sign up</button>
        {error and <p>{error}</p>}
    </div>
}
