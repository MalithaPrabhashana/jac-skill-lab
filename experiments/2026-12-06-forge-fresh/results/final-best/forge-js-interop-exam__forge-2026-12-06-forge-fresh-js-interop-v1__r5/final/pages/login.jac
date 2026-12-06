import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def doSignup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await doLogin();
    }

    async def submit {
        error = "";
        if isSignup {
            await doSignup();
        } else {
            await doLogin();
        }
    }

    <div class="login-container">
        <h2>{"Sign Up" if isSignup else "Log In"}</h2>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); submit(); }}>
            <div class="form-group">
                <input type="text" placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    class="form-input"/>
            </div>
            <div class="form-group">
                <input type="password" placeholder="Password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    class="form-input"/>
            </div>
            {error and <div class="error">{error}</div>}
            <button type="submit" class="form-button">{"Sign Up" if isSignup else "Log In"}</button>
        </form>
        <button onClick={lambda { isSignup = not isSignup; error = ""; }} class="toggle-button">
            {"Already have an account? Log In" if isSignup else "Don't have an account? Sign Up"}
        </button>
        <style>{"""
            .login-container { max-width: 400px; margin: 5rem auto; }
            .form-group { margin-bottom: 1rem; }
            .form-input { width: 100%; padding: 0.75rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; }
            .form-button { width: 100%; margin-bottom: 1rem; }
            .toggle-button { width: 100%; background: #666; }
            .toggle-button:hover { background: #555; }
        """}</style>
    </div>
}
