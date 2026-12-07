import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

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
        <h1>{"Sign Up" if isSignup else "Log In"}</h1>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            {error and <p>{error}</p>}
            <button onClick={lambda {
                if isSignup { signUp(); } else { logIn(); }
            }}>
                {"Sign Up" if isSignup else "Log In"}
            </button>
            <button onClick={lambda { isSignup = not isSignup; error = ""; }}>
                {"Already have an account? Log in" if isSignup else "Need an account? Sign up"}
            </button>
        </div>
    </div>
}
