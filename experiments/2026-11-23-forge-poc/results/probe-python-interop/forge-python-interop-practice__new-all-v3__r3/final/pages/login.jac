import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Username may be taken or password is too short (needs 8+ chars).";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "5rem auto", padding: "2rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
        <h1 style={{ marginBottom: "2rem", textAlign: "center" }}>📝 Reminders</h1>
        <div style={{ marginBottom: "1rem" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                style={{ width: "100%", padding: "0.5rem", marginBottom: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}/>
        </div>
        <div style={{ marginBottom: "1.5rem" }}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                style={{ width: "100%", padding: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}/>
        </div>
        <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
            <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}>Log in</button>
        </div>
        {error and <p style={{ color: "#d32f2f", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}
        <p style={{ textAlign: "center", fontSize: "0.9rem", color: "#666" }}>Password must be at least 8 characters</p>
    </div>
}
