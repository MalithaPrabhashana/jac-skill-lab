import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub Login -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;

    async def logIn {
        isLoading = True;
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
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    button_text: str = "Loading..." if isLoading else "Sign up";
    button_text2: str = "Loading..." if isLoading else "Log in";

    <div style={{ display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh", background: "#f5f5f5" }}>
        <div style={{ background: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px" }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50", marginBottom: "2rem" }}>StudyStream</h1>
            <p style={{ textAlign: "center", color: "#7f8c8d", marginBottom: "2rem" }}>Your AI study helper</p>

            <div style={{ marginBottom: "1rem" }}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}/>
            </div>

            <div style={{ marginBottom: "1.5rem" }}>
                <input placeholder="Password (8+ chars)" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box" }}/>
            </div>

            {error and <div style={{ background: "#fee", color: "#c33", padding: "0.75rem", borderRadius: "4px", marginBottom: "1rem" }}>{error}</div>}

            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{ width: "100%", padding: "0.75rem", background: "#3498db", color: "white", border: "none", borderRadius: "4px", fontSize: "1rem", fontWeight: "bold", cursor: "pointer", marginBottom: "0.5rem" }}>
                {button_text}
            </button>

            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{ width: "100%", padding: "0.75rem", background: "#27ae60", color: "white", border: "none", borderRadius: "4px", fontSize: "1rem", fontWeight: "bold", cursor: "pointer" }}>
                {button_text2}
            </button>
        </div>
    </div>
}
