import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }
import from state { currentUsername }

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
        error = "";
        currentUsername = username;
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

    <div style={{ minHeight: "100vh", display: "flex", alignItems: "center", justifyContent: "center", backgroundColor: "#ecf0f1", padding: "1rem" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 4px 6px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50", marginBottom: "1.5rem" }}>🍳 Recipe Box</h1>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Username</label>
                <input
                    type="text"
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />
            </div>

            <div style={{ marginBottom: "1.5rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Password</label>
                <input
                    type="password"
                    placeholder="Enter password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />
            </div>

            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}

            <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                >
                    Log in
                </button>
            </div>

            <p style={{ textAlign: "center", color: "#7f8c8d", fontSize: "0.9rem" }}>
                Password must be 8+ characters. Sign up with a new username to create an account.
            </p>
        </div>
    </div>
}
