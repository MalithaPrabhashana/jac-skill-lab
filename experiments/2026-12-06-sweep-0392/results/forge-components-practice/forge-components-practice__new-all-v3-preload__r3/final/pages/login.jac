import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h2>🎮 Game Night Scoreboard</h2>
        <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "10px", fontSize: "16px", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "10px", fontSize: "16px", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <div style={{ display: "flex", gap: "10px" }}>
                <button onClick={lambda { signUp(); }} disabled={isLoading}
                    style={{ flex: 1, padding: "10px", fontSize: "16px", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} disabled={isLoading}
                    style={{ flex: 1, padding: "10px", fontSize: "16px", background: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Log in
                </button>
            </div>
        </div>
        {error and <p style={{ color: "red", marginTop: "12px" }}>{error}</p>}
    </div>
}
