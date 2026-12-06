import from "@jac/runtime" { jacSignup, jacLogin, ChangeEvent }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter both username and password";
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
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter both username and password";
            return;
        }
        loading = True;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h2>Journal Login</h2>
        <div style={{ marginBottom: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
                disabled={loading}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box" }}
                disabled={loading}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <button onClick={lambda { signUp(); }} style={{ marginRight: "10px", padding: "8px 16px" }} disabled={loading}>
                {loading and "Loading..." or "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} style={{ padding: "8px 16px" }} disabled={loading}>
                {loading and "Loading..." or "Log in"}
            </button>
        </div>
        {error and <p style={{ color: "red" }}>{error}</p>}
    </div>
}
