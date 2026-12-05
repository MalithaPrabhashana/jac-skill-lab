import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username.strip(), password.strip());
        isLoading = False;
        if not ok {
            error = "Login failed. Check your credentials.";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password.strip());
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed. Username may already exist or password too weak (8+ chars, not common).";
            return;
        }
        await logIn();
    }

    if jacIsLoggedIn() {
        nav("/");
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", fontFamily: "system-ui, sans-serif" }}>
        <h1>Recipe Box</h1>
        <div style={{ border: "1px solid #ccc", padding: "20px", borderRadius: "8px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", boxSizing: "border-box" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { logIn(); } }}
                style={{ width: "100%", padding: "10px", marginBottom: "15px", boxSizing: "border-box" }}/>
            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}
            <div style={{ display: "flex", gap: "10px" }}>
                <button onClick={lambda { signUp(); }} disabled={isLoading} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Sign Up</button>
                <button onClick={lambda { logIn(); }} disabled={isLoading} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Log In</button>
            </div>
        </div>
    </div>
}
