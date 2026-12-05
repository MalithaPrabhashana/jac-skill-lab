import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h1>Shared Documents</h1>
        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; e.target.setCustomValidity(""); }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", fontSize: "14px" }}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; e.target.setCustomValidity(""); }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", fontSize: "14px" }}/>
        </div>
        <div style={{ display: "flex", gap: "10px", marginBottom: "15px" }}>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{ flex: 1, padding: "10px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                {"..." if isLoading else "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{ flex: 1, padding: "10px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                {"..." if isLoading else "Log in"}
            </button>
        </div>
        {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        <p style={{ fontSize: "12px", color: "#666", marginTop: "20px" }}>
            💡 Tip: Password must be 8+ characters. Try "testuser" / "password123"
        </p>
    </div>
}
