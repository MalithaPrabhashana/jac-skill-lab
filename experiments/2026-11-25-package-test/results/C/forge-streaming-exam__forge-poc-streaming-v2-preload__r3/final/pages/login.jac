import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        isLoading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def signUp {
        isLoading = True;
        error = "";
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "5rem auto", padding: "2rem", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h1 style={{ marginTop: 0, textAlign: "center" }}>Study Helper</h1>
        <p style={{ textAlign: "center", color: "#666" }}>Stream answers to your questions in real-time</p>

        <div style={{ marginBottom: "1rem" }}>
            <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Username</label>
            <input
                type="text"
                placeholder="Enter username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={isLoading}
                style={{ width: "100%", padding: "0.75rem", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box" }}
            />
        </div>

        <div style={{ marginBottom: "1.5rem" }}>
            <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Password</label>
            <input
                type="password"
                placeholder="Enter password (8+ chars)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={isLoading}
                style={{ width: "100%", padding: "0.75rem", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box" }}
            />
        </div>

        {error and <p style={{ color: "#d32f2f", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}

        <div style={{ display: "flex", gap: "0.5rem" }}>
            <button
                onClick={lambda { signUp(); }}
                disabled={isLoading}
                style={{ flex: 1, padding: "0.75rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                {isLoading and "..." or "Sign up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={isLoading}
                style={{ flex: 1, padding: "0.75rem", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                {isLoading and "..." or "Log in"}
            </button>
        </div>
    </div>
}
