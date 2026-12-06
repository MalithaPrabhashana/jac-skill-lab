import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub Login -> JsxPage {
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
            .login-container { max-width: 400px; margin: 4rem auto; padding: 2rem; background: white; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
            .login-container h1 { text-align: center; color: #333; margin-top: 0; }
            .login-form { display: flex; flex-direction: column; gap: 1rem; }
            .login-form input { padding: 0.75rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; }
            .login-buttons { display: flex; gap: 0.5rem; }
            .login-buttons button { flex: 1; padding: 0.75rem; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; }
            .signup-btn { background: #28a745; }
            .login-btn { background: #007bff; }
            .error-msg { color: #d32f2f; text-align: center; margin-top: 1rem; }
        """}</style>
        <div className="login-container">
            <h1>My Journal</h1>
            <div className="login-form">
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <div className="login-buttons">
                    <button className="signup-btn" onClick={lambda { signUp(); }}>Sign up</button>
                    <button className="login-btn" onClick={lambda { logIn(); }}>Log in</button>
                </div>
                {error and <p className="error-msg">{error}</p>}
            </div>
        </div>
    </div>
}
