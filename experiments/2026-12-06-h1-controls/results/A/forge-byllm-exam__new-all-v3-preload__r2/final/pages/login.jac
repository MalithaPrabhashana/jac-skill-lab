import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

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
        <h1 style={{ marginTop: "0" }}>Feedback Logger</h1>
        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" and not isSigningUp { logIn(); } }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box" }}/>
        </div>
        <div style={{ display: "flex", gap: "10px", marginBottom: "10px" }}>
            <button onClick={lambda { signUp(); }} style={{ flex: "1", padding: "8px", cursor: "pointer" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ flex: "1", padding: "8px", cursor: "pointer" }}>Log in</button>
        </div>
        {error and <p style={{ color: "#d32f2f", marginTop: "10px" }}>{error}</p>}
    </div>
}
