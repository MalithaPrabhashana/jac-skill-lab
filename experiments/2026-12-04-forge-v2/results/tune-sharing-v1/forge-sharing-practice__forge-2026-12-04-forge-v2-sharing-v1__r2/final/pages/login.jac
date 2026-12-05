import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() {
        nav("/");
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        localStorage.setItem("username", username);
        nav("/");
    }

    async def signUp {
        trimmed: str = password.strip();
        if len(trimmed) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h1>Documents App</h1>
        <div>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" and not isSigningUp { logIn(); } }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" and not isSigningUp { logIn(); } }}
                style={{ width: "100%", padding: "8px", marginBottom: "15px", boxSizing: "border-box" }}
            />
            <button
                onClick={lambda {
                    isSigningUp = True;
                    signUp();
                    isSigningUp = False;
                }}
                style={{ width: "48%", padding: "8px", marginRight: "4%", cursor: "pointer" }}>
                Sign up
            </button>
            <button
                onClick={lambda { logIn(); }}
                style={{ width: "48%", padding: "8px", cursor: "pointer" }}>
                Log in
            </button>
            {error and <p style={{ color: "#cc0000", marginTop: "10px" }}>{error}</p>}
        </div>
    </div>
}
