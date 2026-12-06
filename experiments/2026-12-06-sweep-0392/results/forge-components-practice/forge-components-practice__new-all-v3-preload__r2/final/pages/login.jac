import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5", padding: "1rem" }}>
        <div style={{ backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", padding: "2rem", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50", marginBottom: "0.5rem", fontSize: "1.8rem" }}>🎮 Game Night Scoreboard</h1>
            <p style={{ textAlign: "center", color: "#666", marginBottom: "1.5rem" }}>Sign up or log in to get started</p>

            <div style={{ marginBottom: "1.5rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#333", fontWeight: "500" }}>Username</label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}
                />
            </div>

            <div style={{ marginBottom: "1.5rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#333", fontWeight: "500" }}>Password</label>
                <input
                    type="password"
                    placeholder="At least 8 characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}
                />
            </div>

            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}

            <div style={{ display: "flex", gap: "1rem" }}>
                <button onClick={lambda { signUp(); }} style={{ flex: "1", padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", fontSize: "1rem", cursor: "pointer", fontWeight: "500" }}>
                    Sign Up
                </button>
                <button onClick={lambda { logIn(); }} style={{ flex: "1", padding: "0.75rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", fontSize: "1rem", cursor: "pointer", fontWeight: "500" }}>
                    Log In
                </button>
            </div>
        </div>
    </div>
}
