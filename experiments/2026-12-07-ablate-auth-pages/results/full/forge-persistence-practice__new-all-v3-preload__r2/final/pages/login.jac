import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ccc", borderRadius: "5px" }}>
        <h1 style={{ marginBottom: "20px" }}>Keep Notes</h1>
        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px" }}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <button onClick={lambda { signUp(); }}
                style={{ width: "48%", padding: "8px", marginRight: "4%", cursor: "pointer", border: "1px solid #0066cc", borderRadius: "3px", backgroundColor: "#f0f7ff", color: "#0066cc" }}>Sign up</button>
            <button onClick={lambda { logIn(); }}
                style={{ width: "48%", padding: "8px", cursor: "pointer", border: "1px solid #0066cc", borderRadius: "3px", backgroundColor: "#0066cc", color: "white" }}>Log in</button>
        </div>
        {error and <p style={{ color: "#cc0000", marginTop: "10px" }}>{error}</p>}
    </div>
}
