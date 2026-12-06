import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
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

    <div style={{ maxWidth: "400px", margin: "5rem auto" }}>
        <h2>Welcome to Journal</h2>
        <div style={{ marginBottom: "1rem" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "0.5rem", marginBottom: "0.5rem", boxSizing: "border-box" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "0.5rem", marginBottom: "1rem", boxSizing: "border-box" }}/>
            <div style={{ display: "flex", gap: "0.5rem" }}>
                <button onClick={lambda { signUp(); }} disabled={loading}
                    style={{ flex: 1, padding: "0.5rem", cursor: "pointer" }}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} disabled={loading}
                    style={{ flex: 1, padding: "0.5rem", cursor: "pointer" }}>
                    Log in
                </button>
            </div>
        </div>
        {error and <p style={{ color: "red" }}>{error}</p>}
    </div>
}
