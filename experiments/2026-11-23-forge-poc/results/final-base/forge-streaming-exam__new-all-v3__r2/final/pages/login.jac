import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div class="login-container">
        <div class="login-box">
            <h1>Study Helper</h1>

            <div class="form-group">
                <label>Username</label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                />
            </div>

            <div class="form-group">
                <label>Password</label>
                <input
                    type="password"
                    placeholder="8+ characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    onKeyDown={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" {
                            logIn();
                        }
                    }}
                />
            </div>

            {error and <div class="error-message">{error}</div>}

            <div class="button-group">
                <button class="btn btn-primary" onClick={lambda { logIn(); }}>
                    Log in
                </button>
                <button class="btn btn-success" onClick={lambda { signUp(); }}>
                    Sign up
                </button>
            </div>

            <p class="help-text">
                Passwords must be 8+ characters and not commonly used.
            </p>
        </div>
    </div>
}
