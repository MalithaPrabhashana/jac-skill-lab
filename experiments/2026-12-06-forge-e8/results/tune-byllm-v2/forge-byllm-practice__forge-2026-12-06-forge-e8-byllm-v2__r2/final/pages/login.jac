import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            isLoading = False;
            return;
        }
        nav("/");
    }

    async def signUp {
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            isLoading = False;
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "0 auto", padding: "2rem" }}>
        <h2>Welcome to Briefly</h2>
        <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            <input
                type="password"
                placeholder="Password (8+ characters)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
            />
            {error and <p style={{ color: "#ff6b6b", margin: 0 }}>{error}</p>}
            <div style={{ display: "flex", gap: "1rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    disabled={isLoading}
                    style={{ flex: 1, padding: "0.5rem", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}
                >
                    {isLoading and "Loading..." or "Sign up"}
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    disabled={isLoading}
                    style={{ flex: 1, padding: "0.5rem", background: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem" }}
                >
                    {isLoading and "Loading..." or "Log in"}
                </button>
            </div>
        </div>
    </div>
}
