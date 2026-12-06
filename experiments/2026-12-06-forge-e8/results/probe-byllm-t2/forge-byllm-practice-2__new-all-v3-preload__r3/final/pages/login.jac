import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{ maxWidth: "400px", margin: "50px auto", fontFamily: "system-ui" }}>
        <h2>Message Triage Manager</h2>
        <p style={{ color: "#666" }}>Sign up or log in to manage your guest messages</p>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ display: "block", marginBottom: "10px", padding: "8px", width: "100%", boxSizing: "border-box" }}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ display: "block", marginBottom: "15px", padding: "8px", width: "100%", boxSizing: "border-box" }}/>
            <button onClick={lambda { signUp(); }} style={{ marginRight: "10px", padding: "8px 16px" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ padding: "8px 16px" }}>Log in</button>
            {error and <p style={{ color: "red", marginTop: "15px" }}>{error}</p>}
        </div>
    </div>
}
