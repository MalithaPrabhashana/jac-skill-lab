import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username.strip(), password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username.strip());
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password);
        if res is None or not res.success {
            error = "Sign up failed - username may already exist";
            return;
        }
        await ensure_profile(username.strip());
        await logIn();
    }

    <div>
        <h1>SharedDocs</h1>
        {not isSignup and <div>
            <h2>Log In</h2>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { logIn(); }}>Log In</button>
            <button onClick={lambda { isSignup = True; error = ""; }}>Create Account</button>
        </div>}
        {isSignup and <div>
            <h2>Create Account</h2>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign Up</button>
            <button onClick={lambda { isSignup = False; error = ""; }}>Back to Log In</button>
        </div>}
        {error and <p>{error}</p>}
    </div>
}
