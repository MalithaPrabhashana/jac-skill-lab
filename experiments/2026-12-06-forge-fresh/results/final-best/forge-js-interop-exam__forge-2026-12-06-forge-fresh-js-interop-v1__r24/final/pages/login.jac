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

    <div>
        <style>{"""
            .login-page { display: flex; flex-direction: column; align-items: center; justify-content: center; min-height: 100vh; background: #f5f5f5; }
            .login-box { background: white; padding: 40px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); width: 300px; }
            .login-box h1 { text-align: center; margin: 0 0 15px 0; font-size: 32px; }
            .login-box h2 { text-align: center; margin: 0 0 30px 0; font-size: 20px; }
            .login-box input { width: 100%; padding: 10px; margin-bottom: 10px; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; font-size: 14px; }
            .login-box button { width: 100%; padding: 10px; margin-bottom: 10px; border: none; border-radius: 4px; cursor: pointer; font-size: 14px; color: white; }
            .signup-btn { background: #2196F3; }
            .signup-btn:hover { background: #1976D2; }
            .login-btn { background: #4CAF50; margin-bottom: 0; }
            .login-btn:hover { background: #45a049; }
            .error-msg { color: #f44336; text-align: center; margin-top: 15px; font-size: 14px; }
        """}</style>
        <div className="login-page">
            <div className="login-box">
                <h1>📔</h1>
                <h2>My Journal</h2>

                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>

                <input placeholder="Password (8+ chars)" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

                <button onClick={lambda { signUp(); }} className="signup-btn">
                    Sign up
                </button>

                <button onClick={lambda { logIn(); }} className="login-btn">
                    Log in
                </button>

                {error and <p className="error-msg">{error}</p>}
            </div>
        </div>
    </div>
}
