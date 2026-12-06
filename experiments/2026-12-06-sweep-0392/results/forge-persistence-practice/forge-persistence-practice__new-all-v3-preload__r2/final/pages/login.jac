import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLogin: bool = True;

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

    <div className="login">
        <div>
            {isLogin and <div>
                <h2>Log In</h2>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button onClick={lambda { logIn(); }}>Log In</button>
                <button onClick={lambda { isLogin = False; }}>Create Account Instead</button>
            </div>}
            {not isLogin and <div>
                <h2>Sign Up</h2>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password (8+ chars)" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button onClick={lambda { signUp(); }}>Sign Up</button>
                <button onClick={lambda { isLogin = True; }}>Log In Instead</button>
            </div>}
            {error and <p>{error}</p>}
        </div>
    </div>
}
