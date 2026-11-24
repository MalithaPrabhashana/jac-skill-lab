import from "@jac/runtime" {
    jacSignup, jacLogin, SignupResult, useNavigate
}

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def signUp {
        loading = True;
        error = "";
        if not username.strip() {
            error = "Username is required";
            loading = False;
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            loading = False;
            return;
        }

        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            loading = False;
            return;
        }

        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after signup";
            loading = False;
            return;
        }

        nav("/");
    }

    async def logIn {
        loading = True;
        error = "";
        if not username.strip() {
            error = "Username is required";
            loading = False;
            return;
        }

        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            loading = False;
            return;
        }

        nav("/");
    }

    <div className="login-container">
        <h2>Linked Notes</h2>
        <div className="login-form">
            <input
                className="login-input"
                placeholder="Username"
                value={username}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            />
            <input
                className="login-input"
                placeholder="Password"
                type="password"
                value={password}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />
            {error and <p className="error">{error}</p>}
            <div className="login-buttons">
                <button
                    className="btn btn-success"
                    onClick={lambda { signUp(); }}
                    disabled={loading}
                >
                    {loading and "Loading..." or "Sign up"}
                </button>
                <button
                    className="btn btn-primary"
                    onClick={lambda { logIn(); }}
                    disabled={loading}
                >
                    {loading and "Loading..." or "Log in"}
                </button>
            </div>
        </div>
        <style>{"""
            .login-container { max-width: 400px; margin: 4rem auto; padding: 2rem; background: white; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
            .login-container h2 { text-align: center; margin-top: 0; }
            .login-form { display: flex; flex-direction: column; gap: 1rem; }
            .login-input { padding: 0.5rem; border: 1px solid #ccc; border-radius: 4px; font-size: 1rem; }
            .login-input:disabled { background: #f0f0f0; cursor: not-allowed; }
            .error { color: red; margin: 0; }
            .login-buttons { display: flex; gap: 1rem; }
            .btn { flex: 1; padding: 0.75rem; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; font-weight: bold; }
            .btn:disabled { opacity: 0.6; cursor: not-allowed; }
            .btn-success { background: #4CAF50; }
            .btn-success:hover:not(:disabled) { background: #45a049; }
            .btn-primary { background: #2196F3; }
            .btn-primary:hover:not(:disabled) { background: #0b7dda; }
        """}</style>
    </div>
}
