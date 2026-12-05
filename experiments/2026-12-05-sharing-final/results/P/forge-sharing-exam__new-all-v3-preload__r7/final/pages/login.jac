import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        localStorage.setItem("recipebox_username", username);
        nav("/");
    }

    async def signUp {
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", width: "90%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", marginBottom: "2rem" }}>🍳 RecipeBox</h1>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Username</label>
                <input type="text" placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}/>
            </div>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Password</label>
                <input type="password" placeholder="8+ characters, avoid common passwords"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}/>
            </div>
            {error and <p style={{ color: "red", marginBottom: "1rem", textAlign: "center" }}>{error}</p>}
            <div style={{ display: "flex", gap: "1rem", marginBottom: "1rem" }}>
                <button onClick={lambda { signUp(); }} disabled={isLoading}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold", opacity: (isLoading and 0.5 or 1) }}>
                    {isLoading and "..." or "Sign Up"}
                </button>
                <button onClick={lambda { logIn(); }} disabled={isLoading}
                    style={{ flex: 1, padding: "0.75rem", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold", opacity: (isLoading and 0.5 or 1) }}>
                    {isLoading and "..." or "Log In"}
                </button>
            </div>
        </div>
    </div>
}
