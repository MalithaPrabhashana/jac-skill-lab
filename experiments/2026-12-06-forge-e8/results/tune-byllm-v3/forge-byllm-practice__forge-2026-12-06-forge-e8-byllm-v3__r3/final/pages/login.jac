import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div class="auth-container">
        <div class="auth-box">
            <h2>Briefly</h2>
            <p>Summarize text. Keep a list.</p>
            <div class="form-group">
                <input
                    type="text"
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                />
            </div>
            <div class="form-group">
                <input
                    type="password"
                    placeholder="Password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                />
            </div>
            {error and <p class="error">{error}</p>}
            <div class="button-group">
                <button onClick={lambda { signUp(); }}>Sign up</button>
                <button onClick={lambda { logIn(); }}>Log in</button>
            </div>
        </div>
    </div>
}
