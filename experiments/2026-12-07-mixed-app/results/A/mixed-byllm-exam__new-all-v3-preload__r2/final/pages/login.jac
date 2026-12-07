import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please fill in all fields";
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

    <div style={{
        display: "flex",
        justifyContent: "center",
        alignItems: "center",
        minHeight: "100vh",
        backgroundColor: "#ecf0f1"
    }}>
        <div style={{
            backgroundColor: "white",
            padding: "2rem",
            borderRadius: "8px",
            boxShadow: "0 2px 10px rgba(0,0,0,0.1)",
            width: "100%",
            maxWidth: "400px"
        }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50" }}>📬 Team Inbox</h1>
            <p style={{ textAlign: "center", color: "#7f8c8d", marginBottom: "2rem" }}>
                Shared message management for your team
            </p>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>
                    Username
                </label>
                <input
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        border: "1px solid #bdc3c7",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>

            <div style={{ marginBottom: "1.5rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>
                    Password
                </label>
                <input
                    placeholder="Min 8 characters"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        border: "1px solid #bdc3c7",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>

            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem" }}>❌ {error}</p>}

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
                        fontWeight: "bold"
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
                        fontWeight: "bold"
                    }}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
