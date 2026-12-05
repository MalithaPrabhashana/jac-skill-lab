import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has mode: str = "login";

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

    <div>
        <h1>Recipe Box</h1>
        <div>
            <h2>{"Log In" if mode == "login" else "Sign Up"}</h2>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div>
                {mode == "login" and <button onClick={lambda { logIn(); }}>Log In</button>}
                {mode == "signup" and <button onClick={lambda { signUp(); }}>Sign Up</button>}
            </div>
            <div>
                {mode == "login" and <p>No account? <button onClick={lambda { mode = "signup"; error = ""; }}>Sign up</button></p>}
                {mode == "signup" and <p>Already have an account? <button onClick={lambda { mode = "login"; error = ""; }}>Log in</button></p>}
            </div>
        </div>
    </div>
}
