import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() { nav("/"); }
    }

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
            <h1>Team Inbox</h1>
            <p class="subtitle">Shared customer message management</p>

            <div class="form-group">
                <label>Username</label>
                <input
                    type="text"
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                />
            </div>

            <div class="form-group">
                <label>Password</label>
                <input
                    type="password"
                    placeholder="Password (8+ characters)"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                />
            </div>

            {error and <p class="error">{error}</p>}

            <div class="button-group">
                <button class="btn-primary" onClick={lambda { signUp(); }}>Sign Up</button>
                <button class="btn-secondary" onClick={lambda { logIn(); }}>Log In</button>
            </div>
        </div>

        <style>{"""
            .login-container { display: flex; align-items: center; justify-content: center; min-height: 100vh; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
            .login-box { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 10px 25px rgba(0,0,0,0.2); width: 100%; max-width: 400px; }
            .login-box h1 { margin: 0 0 0.5rem 0; text-align: center; color: #333; }
            .subtitle { text-align: center; color: #666; margin: 0 0 2rem 0; }
            .form-group { margin-bottom: 1rem; }
            .form-group label { display: block; margin-bottom: 0.5rem; color: #333; font-weight: 500; }
            .form-group input { width: 100%; padding: 0.75rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; }
            .form-group input:focus { outline: none; border-color: #667eea; box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1); }
            .error { color: #d32f2f; margin-bottom: 1rem; text-align: center; }
            .button-group { display: flex; gap: 0.5rem; }
            .btn-primary, .btn-secondary { flex: 1; padding: 0.75rem; border: none; border-radius: 4px; font-size: 1rem; cursor: pointer; font-weight: 500; }
            .btn-primary { background: #667eea; color: white; }
            .btn-primary:hover { background: #5568d3; }
            .btn-secondary { background: #f0f0f0; color: #333; }
            .btn-secondary:hover { background: #e0e0e0; }
        """}</style>
    </div>
}
