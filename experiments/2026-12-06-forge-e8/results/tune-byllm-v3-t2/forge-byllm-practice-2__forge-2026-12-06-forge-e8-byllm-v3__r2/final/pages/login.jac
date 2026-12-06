import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSigningUp: bool = False;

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

    <>
        <style>{"""
        .login-container { display: flex; flex-direction: column; gap: 1.5rem; padding: 2rem; max-width: 400px; margin: 2rem auto; }
        .login-container h2 { margin-top: 0; }
        .login-container p { color: #666; font-size: 0.95rem; margin-top: 0; }
        .input-group { display: flex; flex-direction: column; gap: 0.75rem; }
        .input-group input { padding: 0.75rem; border: 1px solid #ccc; border-radius: 4px; font-size: 1rem; }
        .error { color: #d32f2f; background-color: #ffebee; padding: 0.75rem; border-radius: 4px; }
        .button-group { display: flex; gap: 0.75rem; }
        .button-group button { flex: 1; padding: 0.75rem; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; }
        .button-signup { background-color: #2c3e50; }
        .button-login { background-color: #27ae60; }
        """}</style>
        <div class="login-container">
            <h2>Welcome</h2>
            <p>Sign up or log in to manage your guest messages</p>

            <div class="input-group">
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                />
                <input
                    placeholder="Password (8+ chars)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                />
            </div>

            {error and <p class="error">{error}</p>}

            <div class="button-group">
                <button class="button-signup" onClick={lambda { signUp(); }}>Sign up</button>
                <button class="button-login" onClick={lambda { logIn(); }}>Log in</button>
            </div>
        </div>
    </>
}
