import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, jacIsLoggedIn, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/people");
        }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        nav("/people");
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
        <h1>Sign in</h1>
        <input value={username} placeholder="Username"
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input type="password" value={password} placeholder="Password"
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { logIn(); }}>Log in</button>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        {error and <p>{error}</p>}
    </div>
}
