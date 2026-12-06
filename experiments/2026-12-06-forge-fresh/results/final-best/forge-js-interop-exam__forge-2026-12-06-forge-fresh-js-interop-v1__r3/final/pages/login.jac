import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "50px auto" }}>
        <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "8px", fontSize: "16px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { logIn(); } }}
                style={{ padding: "8px", fontSize: "16px" }}/>
            <div style={{ display: "flex", gap: "8px" }}>
                <button onClick={lambda { signUp(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Sign up</button>
                <button onClick={lambda { logIn(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Log in</button>
            </div>
            {error and <p style={{ color: "red", margin: 0 }}>{error}</p>}
        </div>
    </div>
}
