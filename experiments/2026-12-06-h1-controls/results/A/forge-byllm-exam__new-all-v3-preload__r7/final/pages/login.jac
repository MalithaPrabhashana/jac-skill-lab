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
        <h1>Feedback Log</h1>
        {mode == "login" and <div>
            <p>Log in to your feedback account</p>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { logIn(); }}>Log in</button>
            <button onClick={lambda { mode = "signup"; error = ""; }}>Create new account</button>
        </div>}
        {mode == "signup" and <div>
            <p>Create a new account</p>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { mode = "login"; error = ""; }}>Back to login</button>
        </div>}
        {error and <p>{error}</p>}
    </div>
}
