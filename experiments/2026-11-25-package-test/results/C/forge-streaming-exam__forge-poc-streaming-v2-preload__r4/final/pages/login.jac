import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        username = "";
        password = "";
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
        <div class="card">
            <h1 class="text-center">StudyStream</h1>
            <p class="text-center text-muted">Learn with AI-powered answers</p>

            <div class="button-group">
                <button onClick={lambda { isSignup = False; error = ""; }} class={isSignup and "btn-toggle" or "btn-toggle active"}>
                    Log In
                </button>
                <button onClick={lambda { isSignup = True; error = ""; }} class={isSignup and "btn-toggle active" or "btn-toggle"}>
                    Sign Up
                </button>
            </div>

            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>

            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

            <button onClick={lambda { if isSignup { signUp(); } else { logIn(); } }} class="btn-primary">
                {isSignup and "Sign Up" or "Log In"}
            </button>

            {error and <p class="error">{error}</p>}
        </div>
    </div>
}
