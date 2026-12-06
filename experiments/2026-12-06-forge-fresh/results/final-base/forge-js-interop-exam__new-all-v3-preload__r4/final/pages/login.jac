import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div>
        <h2>Journal</h2>
        <form onSubmit={lambda (e: FormEvent) {
            e.preventDefault();
            signUp();
        }}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            />
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />
            <button type="submit">Sign up</button>
        </form>
        <div>
            <button onClick={lambda { logIn(); }}>Already have account? Log in</button>
        </div>
        {error and <p>{error}</p>}
    </div>
}
