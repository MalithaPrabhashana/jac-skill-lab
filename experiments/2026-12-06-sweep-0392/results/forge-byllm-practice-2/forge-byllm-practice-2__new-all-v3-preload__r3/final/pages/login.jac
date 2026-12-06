import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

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

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        error = "";
        if isSignUp { await signUp(); }
        else { await logIn(); }
    }

    <div>
        <h1>Message Triage - Login</h1>
        <form onSubmit={handleSubmit}>
            <div>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                />
            </div>
            <div>
                <input
                    placeholder="Password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                />
            </div>
            <div>
                <button type="submit">{"Sign up" if isSignUp else "Log in"}</button>
            </div>
        </form>
        {error and <p>{error}</p>}
        <p>
            {"Already have an account? " if isSignUp else "Need an account? "}
            <a href="#" onClick={lambda (e: MouseEvent) { e.preventDefault(); isSignUp = not isSignUp; }}>
                {"Log in" if isSignUp else "Sign up"}
            </a>
        </p>
    </div>
}
