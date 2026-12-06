import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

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

    <div style={{ maxWidth: "400px", margin: "0 auto", padding: "2rem", textAlign: "center" }}>
        <h2>Welcome to Briefly</h2>
        <p>Paste long emails, articles, and notes to get short summaries.</p>

        <div style={{ display: "flex", flexDirection: "column", gap: "1rem", marginTop: "2rem" }}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            <input
                type="password"
                placeholder="Password (8+ characters)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            {error and <p style={{ color: "red", margin: "0" }}>{error}</p>}

            <div style={{ display: "flex", gap: "1rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{ flex: "1", padding: "0.75rem", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{ flex: "1", padding: "0.75rem", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
