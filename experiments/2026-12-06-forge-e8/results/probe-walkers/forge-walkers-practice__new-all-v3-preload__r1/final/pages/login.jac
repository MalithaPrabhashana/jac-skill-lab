import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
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

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", marginBottom: "2rem", color: "#2c3e50" }}>🗺️ Trip Planner</h1>
            <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}/>
                {error and <p style={{ color: "#e74c3c", textAlign: "center", marginBottom: "0.5rem" }}>{error}</p>}
                <button onClick={lambda { signUp(); }} style={{ backgroundColor: "#27ae60", color: "white", border: "none", padding: "0.75rem", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} style={{ backgroundColor: "#3498db", color: "white", border: "none", padding: "0.75rem", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}>
                    Log in
                </button>
            </div>
        </div>
    </div>
}
