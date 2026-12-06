import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{ maxWidth: "400px", margin: "2rem auto", padding: "2rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
        <h2 style={{ textAlign: "center", marginBottom: "1.5rem" }}>Bakery Feedback Log</h2>
        <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
            <input
                placeholder="Username"
                type="text"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            {error and <p style={{ color: "#d32f2f", margin: "0" }}>{error}</p>}
            <button
                onClick={lambda { signUp(); }}
                style={{ padding: "0.75rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
            >Sign up</button>
            <button
                onClick={lambda { logIn(); }}
                style={{ padding: "0.75rem", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
            >Log in</button>
        </div>
    </div>
}
