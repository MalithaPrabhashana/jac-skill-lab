import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            loading = False;
            return;
        }
        await logIn();
    }

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <div style={{ backgroundColor: "white", padding: "40px", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ marginBottom: "30px", textAlign: "center", color: "#333" }}>Team Inbox</h1>
            <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "12px", marginBottom: "12px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />
                <input
                    placeholder="Password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "12px", marginBottom: "12px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                />
                <div style={{ display: "flex", gap: "12px", marginBottom: "12px" }}>
                    <button
                        onClick={lambda { signUp(); }}
                        disabled={loading}
                        style={{ flex: 1, padding: "12px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px" }}
                    >
                        Sign up
                    </button>
                    <button
                        onClick={lambda { logIn(); }}
                        disabled={loading}
                        style={{ flex: 1, padding: "12px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px" }}
                    >
                        Log in
                    </button>
                </div>
            </form>
            {error and <p style={{ color: "#d32f2f", marginTop: "12px", textAlign: "center" }}>{error}</p>}
            <p style={{ fontSize: "12px", color: "#999", marginTop: "20px", textAlign: "center" }}>
                Passwords must be 8+ characters
            </p>
        </div>
    </div>
}
