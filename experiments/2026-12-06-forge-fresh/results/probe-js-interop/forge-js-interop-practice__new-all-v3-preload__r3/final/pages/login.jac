import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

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

    <div>
        <style>{"""
            .login-container { max-width: 400px; margin: 50px auto; padding: 20px; border: 1px solid #ddd; border-radius: 8px; }
            .login-container h1 { text-align: center; }
            .login-container input { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px; box-sizing: border-box; margin-bottom: 15px; }
            .login-buttons { display: flex; gap: 10px; margin-bottom: 15px; }
            .login-buttons button { flex: 1; padding: 10px; border: none; border-radius: 4px; cursor: pointer; color: white; font-size: 14px; }
            .login-buttons button:first-child { background: #4CAF50; }
            .login-buttons button:last-child { background: #2196F3; }
            .login-buttons button:hover { opacity: 0.9; }
            .login-error { color: #d32f2f; text-align: center; }
        """}</style>
        <div class="login-container">
            <h1>Workout Log</h1>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <div class="login-buttons">
                <button onClick={lambda { signUp(); }}>Sign up</button>
                <button onClick={lambda { logIn(); }}>Log in</button>
            </div>
            {error and <p class="login-error">{error}</p>}
        </div>
    </div>
}
