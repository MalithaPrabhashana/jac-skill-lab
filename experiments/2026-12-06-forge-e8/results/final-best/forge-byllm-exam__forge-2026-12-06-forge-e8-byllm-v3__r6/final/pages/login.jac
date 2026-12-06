import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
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
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50", marginBottom: "1.5rem" }}>Feedback Log</h1>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Username</label>
                <input
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}
                />
            </div>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Password</label>
                <input
                    placeholder="Enter password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}
                />
            </div>

            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}

            <div style={{ display: "flex", gap: "1rem", marginTop: "1.5rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    disabled={isLoading}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    disabled={isLoading}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
