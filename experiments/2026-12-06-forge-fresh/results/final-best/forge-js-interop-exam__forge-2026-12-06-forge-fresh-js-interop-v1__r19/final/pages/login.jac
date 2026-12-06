import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    can with [jacIsLoggedIn()] entry {
        if jacIsLoggedIn() { nav("/"); }
    }

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "300px", margin: "50px auto" }}>
        <h1>Journal</h1>
        <div style={{ marginBottom: "20px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; if error { error = ""; } }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; if error { error = ""; } }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
        </div>
        <div style={{ marginBottom: "20px", display: "flex", gap: "10px" }}>
            <button onClick={lambda { signUp(); }} disabled={loading} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={loading} style={{ flex: 1, padding: "10px", cursor: "pointer" }}>Log in</button>
        </div>
        {error and <p style={{ color: "#cc0000", fontSize: "14px" }}>{error}</p>}
    </div>
}
