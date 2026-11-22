import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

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
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Use 8+ characters and a less common password.";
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

    <div className="auth-page">
        <h1>LinkedNotes</h1>
        <form onSubmit={submit}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button className="primary" type="submit">{"Sign up" if mode == "signup" else "Log in"}</button>
        </form>
        {error and <p className="error">{error}</p>}
        <p className="muted">
            {"Already have an account? " if mode == "signup" else "No account yet? "}
            <button onClick={lambda { mode = "login" if mode == "signup" else "signup"; error = ""; }}>
                {"Log in" if mode == "signup" else "Sign up"}
            </button>
        </p>
    </div>
}
