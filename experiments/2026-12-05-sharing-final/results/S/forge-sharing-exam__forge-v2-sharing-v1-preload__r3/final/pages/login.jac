import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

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
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div class="auth-container">
        <div class="auth-box">
            <h1>🍳 Recipe Box</h1>
            <p class="subtitle">{"Create an account" if isSignUp else "Sign in to your recipes"}</p>

            <input class="input" placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input class="input" placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>

            {error and <p class="error">{error}</p>}

            <div class="button-group">
                <button class="btn btn-primary" onClick={lambda { if isSignUp { signUp(); } else { logIn(); } }}>
                    {"Sign up" if isSignUp else "Log in"}
                </button>
            </div>

            <p class="toggle">
                {<span>Already have an account? <button class="link-btn" onClick={lambda { isSignUp = False; error = ""; }}>Log in</button></span> if isSignUp else <span>Don't have an account? <button class="link-btn" onClick={lambda { isSignUp = True; error = ""; }}>Sign up</button></span>}
            </p>
        </div>

        <style>{"""
            .auth-container {
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            }
            .auth-box {
                background: white;
                padding: 3rem;
                border-radius: 8px;
                box-shadow: 0 10px 25px rgba(0,0,0,0.2);
                width: 100%;
                max-width: 400px;
            }
            .auth-box h1 {
                text-align: center;
                color: #2c3e50;
                margin-bottom: 0.5rem;
                font-size: 2rem;
            }
            .subtitle {
                text-align: center;
                color: #7f8c8d;
                margin-bottom: 2rem;
            }
            .input {
                width: 100%;
                padding: 0.75rem;
                margin-bottom: 1rem;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 1rem;
            }
            .input:focus {
                outline: none;
                border-color: #667eea;
                box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
            }
            .error {
                color: #e74c3c;
                margin-bottom: 1rem;
                font-size: 0.9rem;
            }
            .button-group {
                display: flex;
                gap: 1rem;
                margin-bottom: 1.5rem;
            }
            .btn {
                flex: 1;
                padding: 0.75rem;
                border: none;
                border-radius: 4px;
                font-size: 1rem;
                cursor: pointer;
                transition: all 0.2s;
            }
            .btn-primary {
                background: #667eea;
                color: white;
            }
            .btn-primary:hover {
                background: #5568d3;
            }
            .toggle {
                text-align: center;
                color: #7f8c8d;
            }
            .link-btn {
                background: none;
                border: none;
                color: #667eea;
                cursor: pointer;
                text-decoration: underline;
                font-size: 1rem;
            }
            .link-btn:hover {
                color: #5568d3;
            }
        """}</style>
    </div>
}
