import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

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
        <style>{"body { font-family: system-ui, sans-serif; margin: 0; } .auth-container { max-width: 400px; margin: 4rem auto; } .auth-container h1 { text-align: center; } .form-group { margin-bottom: 1rem; } .form-group label { display: block; margin-bottom: 0.5rem; font-weight: bold; } .form-group input { width: 100%; padding: 0.5rem; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; } .buttons { display: flex; gap: 1rem; } .buttons button { flex: 1; padding: 0.75rem; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; } .btn-primary { background: #0066cc; color: white; } .btn-primary:hover { background: #0052a3; } .btn-secondary { background: #f0f0f0; color: #333; } .btn-secondary:hover { background: #e0e0e0; } .error { color: #d32f2f; margin-top: 1rem; padding: 0.5rem; background: #ffebee; border-radius: 4px; } .toggle { text-align: center; margin-top: 1rem; } .toggle button { background: none; border: none; color: #0066cc; cursor: pointer; text-decoration: underline; }"}</style>
        <div class="auth-container">
            <h1>{isSignup and "Sign Up" or "Log In"}</h1>
            <div class="form-group">
                <label>Username</label>
                <input
                    type="text"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    placeholder="Enter username"
                />
            </div>
            <div class="form-group">
                <label>Password</label>
                <input
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    placeholder="Enter password"
                />
            </div>
            <div class="buttons">
                {isSignup and <button class="btn-primary" onClick={lambda { signUp(); }}>Sign Up</button>}
                {not isSignup and <button class="btn-primary" onClick={lambda { logIn(); }}>Log In</button>}
                <button class="btn-secondary" onClick={lambda { isSignup = not isSignup; error = ""; }}>
                    {isSignup and "Back to Login" or "Create Account"}
                </button>
            </div>
            {error and <div class="error">{error}</div>}
        </div>
    </div>
}
