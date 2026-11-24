import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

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

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <div style={{ width: "100%", maxWidth: "400px", padding: "2rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)" }}>
            <h1 style={{ textAlign: "center", marginBottom: "2rem", color: "#2c3e50" }}>Study Helper</h1>

            <div style={{ marginBottom: "1rem" }}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box", marginBottom: "0.5rem" }}
                />
                <input
                    placeholder="Password (8+ chars)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}
                />
            </div>

            <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{
                        flex: 1,
                        padding: "0.75rem",
                        backgroundColor: "#27ae60",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem"
                    }}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{
                        flex: 1,
                        padding: "0.75rem",
                        backgroundColor: "#3498db",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem"
                    }}
                >
                    Log in
                </button>
            </div>

            {error and <p style={{ color: "#e74c3c", textAlign: "center" }}>{error}</p>}
        </div>
    </div>
}
