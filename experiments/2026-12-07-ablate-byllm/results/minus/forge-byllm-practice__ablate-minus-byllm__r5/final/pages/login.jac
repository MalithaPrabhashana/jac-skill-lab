import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ccc", borderRadius: "8px" }}>
        <h1 style={{ marginBottom: "20px" }}>Briefly</h1>
        <p style={{ color: "#666", marginBottom: "20px" }}>Summarize articles and emails quickly</p>

        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "14px" }}/>
        </div>

        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "14px" }}/>
        </div>

        <div style={{ display: "flex", gap: "10px" }}>
            <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "10px", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "14px" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "10px", background: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "14px" }}>Log in</button>
        </div>

        {error and <p style={{ color: "#d32f2f", marginTop: "15px" }}>{error}</p>}
    </div>
}
