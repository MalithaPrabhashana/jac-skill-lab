import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Invalid username or password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Could not sign up. Try a different username or a longer password (8+ characters).";
            return;
        }
        await logIn();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if mode == "signup" {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div className="auth-wrap">
        <style>{"""
            .auth-wrap { max-width: 360px; margin: 80px auto; padding: 0 16px; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; }
            .auth-title { color: #0a66c2; text-align: center; }
            .auth-sub { text-align: center; }
            .auth-full { width: 100%; }
            .auth-toggle { text-align: center; margin-top: 14px; }
        """}</style>
        <h1 className="auth-title">ProNet</h1>
        <p className="muted auth-sub">Your small professional network.</p>
        <div className="card">
            <h2>{"Sign up" if mode == "signup" else "Log in"}</h2>
            <form onSubmit={submit}>
                <label>Username</label>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <label>Password</label>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                {error and <p className="error">{error}</p>}
                <button type="submit" className="btn auth-full">
                    {"Sign up" if mode == "signup" else "Log in"}
                </button>
            </form>
            <p className="muted auth-toggle">
                {"Already have an account? " if mode == "signup" else "New here? "}
                <a href="#" onClick={lambda (e: MouseEvent) {
                    e.preventDefault();
                    mode = "login" if mode == "signup" else "signup";
                    error = "";
                }}>{"Log in" if mode == "signup" else "Sign up"}</a>
            </p>
        </div>
    </div>
}
