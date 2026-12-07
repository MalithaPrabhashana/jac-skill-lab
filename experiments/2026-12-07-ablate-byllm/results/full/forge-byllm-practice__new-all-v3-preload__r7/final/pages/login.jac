import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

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

    if jacIsLoggedIn() { nav("/"); }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h1>{<span>Sign Up</span> if isSignUp else <span>Log In</span>}</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{ display: "block", width: "100%", padding: "8px", margin: "10px 0", boxSizing: "border-box" }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{ display: "block", width: "100%", padding: "8px", margin: "10px 0", boxSizing: "border-box" }}/>
        {error and <p style={{ color: "red" }}>{error}</p>}
        <div style={{ display: "flex", gap: "10px", marginTop: "15px" }}>
            <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Sign Up</button>
            <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Log In</button>
        </div>
        <p style={{ fontSize: "0.9em", color: "#666", marginTop: "15px" }}>
            Passwords need 8+ characters and must not be common.
        </p>
    </div>
}
