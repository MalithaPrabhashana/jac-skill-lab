import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check username and password.";
            return;
        }
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Try another username or longer password.";
            return;
        }
        await logIn();
    }

    login_btn_bg = "#0066cc" if mode == "login" else "#f0f0f0";
    login_btn_color = "white" if mode == "login" else "black";
    signup_btn_bg = "#0066cc" if mode == "signup" else "#f0f0f0";
    signup_btn_color = "white" if mode == "signup" else "black";
    submit_text = "Log in" if mode == "login" else "Create Account";

    <div style={{ maxWidth: "400px", margin: "5rem auto", padding: "2rem", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h1 style={{ textAlign: "center", marginBottom: "2rem" }}>📚 Study Helper</h1>

        <div style={{ marginBottom: "1rem" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", marginBottom: "0.5rem", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
            />
        </div>

        <div style={{ marginBottom: "1.5rem" }}>
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", marginBottom: "0.5rem", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
            />
        </div>

        {error and <p style={{ color: "red", marginBottom: "1rem", fontSize: "0.9rem" }}>{error}</p>}

        <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
            <button
                onClick={lambda { mode = "login"; error = ""; }}
                style={{ flex: 1, padding: "0.75rem", cursor: "pointer", background: login_btn_bg, color: login_btn_color, border: "none", borderRadius: "4px", fontSize: "1rem" }}
            >
                Log in
            </button>
            <button
                onClick={lambda { mode = "signup"; error = ""; }}
                style={{ flex: 1, padding: "0.75rem", cursor: "pointer", background: signup_btn_bg, color: signup_btn_color, border: "none", borderRadius: "4px", fontSize: "1rem" }}
            >
                Sign up
            </button>
        </div>

        <button
            onClick={lambda { if mode == "login" { logIn(); } else { signUp(); } }}
            style={{ width: "100%", padding: "0.75rem", background: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
        >
            {submit_text}
        </button>
    </div>
}
