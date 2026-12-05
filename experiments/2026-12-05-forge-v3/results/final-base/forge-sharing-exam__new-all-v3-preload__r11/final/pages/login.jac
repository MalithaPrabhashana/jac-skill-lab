import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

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

    if jacIsLoggedIn() {
        nav("/");
        return <div></div>;
    }

    <div style={{ maxWidth: "400px", margin: "2rem auto" }}>
        <h1 style={{ textAlign: "center" }}>🍳 RecipeBox</h1>
        <div style={{ background: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Username</label>
                <input
                    type="text"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box" }}
                    placeholder="Enter username"
                />
            </div>
            <div style={{ marginBottom: "1.5rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Password</label>
                <input
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box" }}
                    placeholder="Enter password (8+ characters)"
                />
            </div>
            {error and <p style={{ color: "red", marginBottom: "1rem" }}>{error}</p>}
            <div style={{ display: "flex", gap: "0.5rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{ flex: 1, padding: "0.75rem", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{ flex: 1, padding: "0.75rem", background: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Log in
                </button>
            </div>
        </div>
    </div>
}
