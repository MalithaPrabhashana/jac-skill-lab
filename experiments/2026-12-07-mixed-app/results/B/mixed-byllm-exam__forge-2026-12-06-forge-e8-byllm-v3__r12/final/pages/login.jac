import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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
        <h1>📬 Team Inbox</h1>
        <p>Shared inbox for customer messages</p>

        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>

        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

        <div>
            <button onClick={lambda { signUp(); }}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}>
                Log in
            </button>
        </div>

        {error and <div>
            {error}
        </div>}

        <p>
            Sign up for a new account or log in with existing credentials
        </p>
    </div>
}
