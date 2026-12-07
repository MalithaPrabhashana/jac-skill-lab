import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
        }
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
        } else {
            await logIn();
        }
    }

    <div>
        <h1>Trip Planner</h1>
        {mode == "login" and <p>Sign in to your account</p>}
        {mode == "signup" and <p>Create a new account</p>}

        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            placeholder="Password (min 8 characters)"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />

        <button
            onClick={lambda {
                if mode == "login" { logIn(); }
                else { signUp(); }
            }}
        >
            {mode == "login" and "Log in"}
            {mode == "signup" and "Sign up"}
        </button>
        <button
            onClick={lambda {
                if mode == "login" { mode = "signup"; }
                else { mode = "login"; }
            }}
        >
            {mode == "login" and "Need account?"}
            {mode == "signup" and "Have account?"}
        </button>

        {error and <p>{error}</p>}
    </div>
}
