import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def doSignup {
        if len(username.strip()) < 3 or len(password.strip()) < 8 {
            error = "Username must be 3+ chars, password 8+ chars";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = res.error if res and res.error else "Sign up failed";
            return;
        }
        await doLogin();
    }

    async def doLogin {
        if not username.strip() or not password.strip() {
            error = "Enter username and password";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    signup_text: str = "Processing..." if isLoading else "Sign Up";
    login_text: str = "Processing..." if isLoading else "Log In";

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5", fontFamily: "system-ui, -apple-system, sans-serif" }}>
        <div style={{ width: "100%", maxWidth: "400px", padding: "2rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2 style={{ textAlign: "center", marginBottom: "2rem", color: "#333" }}>📚 Study Helper</h2>

            <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    disabled={isLoading}
                    style={{ padding: "0.75rem", fontSize: "1rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />
                <input
                    placeholder="Password (8+ chars)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    disabled={isLoading}
                    style={{ padding: "0.75rem", fontSize: "1rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />

                <button
                    onClick={lambda { doSignup(); }}
                    disabled={isLoading or not username.strip() or not password.strip()}
                    style={{ padding: "0.75rem", fontSize: "1rem", backgroundColor: "#4caf50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >
                    {signup_text}
                </button>

                <button
                    onClick={lambda { doLogin(); }}
                    disabled={isLoading or not username.strip() or not password.strip()}
                    style={{ padding: "0.75rem", fontSize: "1rem", backgroundColor: "#1976d2", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >
                    {login_text}
                </button>
            </div>

            {error and <p style={{ marginTop: "1rem", color: "#d32f2f", textAlign: "center" }}>{error}</p>}
        </div>
    </div>
}
