import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has loading: bool = False;

    nav = useNavigate();

    can with entry { if jacIsLoggedIn() { nav("/"); } }

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <h2>Sign In</h2>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            {loading and <button disabled={True}>Processing...</button>}
            {not loading and <button onClick={lambda { signUp(); }}>Sign up</button>}
            {not loading and <button onClick={lambda { logIn(); }}>Log in</button>}
            {error and <p>{error}</p>}
        </div>
    </div>
}
