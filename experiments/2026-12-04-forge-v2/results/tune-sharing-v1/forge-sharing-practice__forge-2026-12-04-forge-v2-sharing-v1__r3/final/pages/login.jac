import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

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
            error = "Sign up failed. Password must be 8+ characters and not too common.";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", fontFamily: "system-ui" }}>
        <h1>📄 Shared Documents</h1>
        <div style={{ marginTop: "30px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", boxSizing: "border-box", fontSize: "14px" }}
                disabled={isLoading}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "20px", boxSizing: "border-box", fontSize: "14px" }}
                disabled={isLoading}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { signUp(); } }}/>
            <div style={{ display: "flex", gap: "10px" }}>
                <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "10px", cursor: "pointer", fontSize: "14px" }} disabled={isLoading}>
                    {"..." if isLoading else "Sign up"}
                </button>
                <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "10px", cursor: "pointer", fontSize: "14px" }} disabled={isLoading}>
                    {"..." if isLoading else "Log in"}
                </button>
            </div>
            {error and <p style={{ color: "red", marginTop: "15px" }}>{error}</p>}
        </div>
    </div>
}
