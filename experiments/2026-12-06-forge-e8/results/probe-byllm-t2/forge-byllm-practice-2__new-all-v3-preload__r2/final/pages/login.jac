import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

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

    <div class="login-container">
        <div class="login-box">
            <h1>HostLog</h1>
            <p class="subtitle">Analyze guest messages instantly</p>

            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

            <button class="primary" onClick={lambda {
                if isSignup { signUp(); } else { logIn(); }
            }}>
                {isSignup and "Sign up" or "Log in"}
            </button>

            <button class="link" onClick={lambda { isSignup = not isSignup; error = ""; }}>
                {isSignup and "Already have an account? Log in" or "New here? Create an account"}
            </button>

            {error and <p class="error">{error}</p>}
        </div>
    </div>
}
