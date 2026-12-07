import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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
            .login-container {
                max-width: 300px;
                margin: 4rem auto;
                padding: 2rem;
                background: white;
                border-radius: 8px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            }
            h1 { margin-bottom: 2rem; text-align: center; }
            input {
                width: 100%;
                padding: 0.75rem;
                margin-bottom: 1rem;
                border: 1px solid #ddd;
                border-radius: 4px;
                font: inherit;
            }
            input:focus { outline: none; border-color: #3498db; box-shadow: 0 0 0 3px rgba(52,152,219,0.1); }
            button {
                width: 100%;
                padding: 0.75rem;
                margin-bottom: 0.5rem;
                border: none;
                border-radius: 4px;
                font: inherit;
                font-weight: bold;
                cursor: pointer;
            }
            .signup { background: #27ae60; color: white; }
            .signup:hover { background: #229954; }
            .login { background: #3498db; color: white; }
            .login:hover { background: #2980b9; }
            .error { color: #e74c3c; margin-top: 1rem; }
        """}</style>
        <div class="login-container">
            <h1>Briefly</h1>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button class="signup" onClick={lambda { signUp(); }}>Sign up</button>
            <button class="login" onClick={lambda { logIn(); }}>Log in</button>
            {error and <p class="error">{error}</p>}
        </div>
    </div>
}
