import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate, ChangeEvent }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <h2>Summarizer</h2>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password (8+ chars)" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        {error and <p>{error}</p>}
        <div>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
        </div>
    </div>
}
