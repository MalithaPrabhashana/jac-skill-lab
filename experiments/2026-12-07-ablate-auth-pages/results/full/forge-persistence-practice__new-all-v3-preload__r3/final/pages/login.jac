import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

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
        {isSigningUp and <h1>Create Account</h1>}
        {not isSigningUp and <h1>Log In</h1>}

        <div>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
            />
        </div>

        <div>
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
            />
        </div>

        {error and <p>{error}</p>}

        <div>
            {isSigningUp and <button onClick={lambda { signUp(); }}>Sign up</button>}
            {not isSigningUp and <button onClick={lambda { logIn(); }}>Log in</button>}

            {isSigningUp and <button onClick={lambda { isSigningUp = False; error = ""; }}>Have account?</button>}
            {not isSigningUp and <button onClick={lambda { isSigningUp = True; error = ""; }}>Create one</button>}
        </div>
    </div>
}
