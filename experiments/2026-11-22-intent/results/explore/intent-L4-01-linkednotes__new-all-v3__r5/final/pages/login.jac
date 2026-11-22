import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        mode: str = "login",
        error: str = "";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Invalid username or password.";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Could not sign up. Try a different username or a password with 8+ characters.";
            return;
        }
        await logIn();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        error = "";
        if mode == "signup" {
            await signUp();
        } else {
            await logIn();
        }
    }

    def toggleMode {
        mode = "signup" if mode == "login" else "login";
        error = "";
    }

    <div className="auth-page">
        <div className="auth-card">
            <h1>LinkedNotes</h1>
            <p className="auth-sub">{"Create an account" if mode == "signup" else "Welcome back"}</p>
            <form onSubmit={submit}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button type="submit">{"Sign up" if mode == "signup" else "Log in"}</button>
            </form>
            {error and <p className="error">{error}</p>}
            <button className="link-btn" onClick={lambda { toggleMode(); }}>
                {"Already have an account? Log in" if mode == "signup" else "Need an account? Sign up"}
            </button>
        </div>
    </div>
}
