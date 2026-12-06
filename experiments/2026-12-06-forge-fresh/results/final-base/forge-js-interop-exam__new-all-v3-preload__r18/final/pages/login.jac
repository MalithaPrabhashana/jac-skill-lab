import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <>
    <style>{"""
        .login-page {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: system-ui, -apple-system, sans-serif;
            background-color: #f5f5f5;
        }
        .login-container {
            max-width: 400px;
            width: 100%;
            padding: 20px;
            border: 1px solid #ddd;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            background-color: white;
        }
        .login-container h2 {
            text-align: center;
            margin-top: 0;
        }
        .login-field {
            margin-bottom: 15px;
        }
        .login-field label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        .login-field input {
            width: 100%;
            padding: 8px;
            border: 1px solid #ccc;
            border-radius: 4px;
            box-sizing: border-box;
        }
        .login-buttons {
            display: flex;
            gap: 10px;
            margin-top: 20px;
        }
        .login-btn {
            flex: 1;
            padding: 10px;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-weight: bold;
        }
        .btn-signup {
            background-color: #1976d2;
        }
        .btn-login {
            background-color: #388e3c;
        }
        .login-btn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }
        .login-error {
            color: #d32f2f;
            margin-bottom: 15px;
        }
    """}</style>
    <div class="login-page">
        <div class="login-container">
            <h2>📔 Personal Journal</h2>
            <div class="login-field">
                <label>Username</label>
                <input placeholder="Choose a username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            </div>
            <div class="login-field">
                <label>Password</label>
                <input placeholder="8+ characters" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            </div>
            {error and <p class="login-error">{error}</p>}
            <div class="login-buttons">
                <button class="login-btn btn-signup" onClick={lambda { signUp(); }} disabled={loading}>Sign up</button>
                <button class="login-btn btn-login" onClick={lambda { logIn(); }} disabled={loading}>Log in</button>
            </div>
        </div>
    </div>
    </>
}
