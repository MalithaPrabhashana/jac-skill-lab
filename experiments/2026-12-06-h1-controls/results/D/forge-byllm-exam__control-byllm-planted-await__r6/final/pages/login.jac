import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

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

    <div style={{ maxWidth: "300px", margin: "50px auto", padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        <h1>Feedback Logger</h1>
        <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "8px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "8px" }}/>
            <button onClick={lambda { signUp(); }} style={{ padding: "8px", cursor: "pointer" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ padding: "8px", cursor: "pointer" }}>Log in</button>
        </div>
        {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
    </div>
}
