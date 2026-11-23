import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    async def log_in {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def sign_up {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await log_in();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        error = "";
        if isSignup {
            await sign_up();
        } else {
            await log_in();
        }
    }

    <div>
        <h1>{"Create Account" if isSignup else "Log In"}</h1>
        <form onSubmit={handle_submit}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                autoComplete="username"
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                autoComplete={("new-password" if isSignup else "current-password")}
            />
            <button type="submit">{("Sign Up" if isSignup else "Log In")}</button>
        </form>
        <button onClick={lambda { isSignup = not isSignup; error = ""; }}>
            {("Already have an account? Log in" if isSignup else "Don't have an account? Sign up")}
        </button>
        {error and <p class="error">{error}</p>}
    </div>
}
