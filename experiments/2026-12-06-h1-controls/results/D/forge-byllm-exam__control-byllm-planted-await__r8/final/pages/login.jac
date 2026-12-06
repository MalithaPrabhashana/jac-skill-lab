import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    async def submit {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
            return;
        }

        if isSignup {
            res: SignupResult | None = None;
            res = await jacSignup(username, password);
            if res is None or not res.success {
                error = "Sign up failed";
                return;
            }
        }

        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
    }

    <div class="login-page">
        <div class="login-box">
            <h1>Feedback Log</h1>
            <p>Customer feedback analyzer for your bakery supply shop</p>

            <div class="form">
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

                {<p class="error">{error}</p> if error else <></>}

                <div class="buttons">
                    <button onClick={lambda { submit(); }}>
                        {("Sign up" if isSignup else "Log in")}
                    </button>
                </div>

                <p class="toggle">
                    {("Have an account? " if isSignup else "Don't have an account? ")}
                    <button onClick={lambda { isSignup = not isSignup; error = ""; }}>
                        {("Log in" if isSignup else "Sign up")}
                    </button>
                </p>
            </div>
        </div>

        <style>{"""
            .login-page {
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
                background: #f5f5f5;
            }
            .login-box {
                background: white;
                padding: 40px;
                border-radius: 8px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                width: 100%;
                max-width: 400px;
            }
            .login-box h1 {
                margin: 0 0 10px;
                font-size: 24px;
            }
            .login-box p {
                color: #666;
                margin: 0 0 20px;
                font-size: 14px;
            }
            .form {
                display: flex;
                flex-direction: column;
                gap: 12px;
            }
            .form input {
                padding: 10px;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 14px;
            }
            .form input:focus {
                outline: none;
                border-color: #4CAF50;
            }
            .error {
                color: #d32f2f;
                font-size: 13px;
                margin: 0;
            }
            .buttons {
                display: flex;
                gap: 8px;
            }
            .buttons button {
                flex: 1;
                padding: 10px;
                background: #4CAF50;
                color: white;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                font-size: 14px;
            }
            .buttons button:hover {
                background: #45a049;
            }
            .toggle {
                text-align: center;
                font-size: 13px;
                margin: 0;
            }
            .toggle button {
                background: none;
                border: none;
                color: #4CAF50;
                cursor: pointer;
                text-decoration: underline;
                padding: 0;
            }
        """}</style>
    </div>
}
