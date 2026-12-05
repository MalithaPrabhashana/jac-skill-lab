import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username.strip(), password);
        if not ok {
            error = "Login failed. Check your credentials.";
            return;
        }
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password);
        if res is None or not res.success {
            error = "Sign up failed. Username may already exist.";
            return;
        }
        await logIn();
    }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5", display: "flex", alignItems: "center", justifyContent: "center", padding: "1rem" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", maxWidth: "400px", width: "100%" }}>
            <h1 style={{ textAlign: "center", marginBottom: "2rem" }}>📖 Recipe Box</h1>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Username</label>
                <input
                    type="text"
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
                />
            </div>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Password</label>
                <input
                    type="password"
                    placeholder="Enter password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
                />
            </div>

            {error and <div style={{ color: "#ff6b6b", marginBottom: "1rem", padding: "0.75rem", backgroundColor: "#ffe0e0", borderRadius: "4px" }}>{error}</div>}

            <div style={{ display: "flex", gap: "1rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{ flex: 1, backgroundColor: "#51cf66", color: "white", border: "none", padding: "0.75rem", cursor: "pointer", borderRadius: "4px", fontWeight: "bold", fontSize: "1rem" }}
                >Sign up</button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{ flex: 1, backgroundColor: "#4c6ef5", color: "white", border: "none", padding: "0.75rem", cursor: "pointer", borderRadius: "4px", fontWeight: "bold", fontSize: "1rem" }}
                >Log in</button>
            </div>
        </div>
    </div>
}
