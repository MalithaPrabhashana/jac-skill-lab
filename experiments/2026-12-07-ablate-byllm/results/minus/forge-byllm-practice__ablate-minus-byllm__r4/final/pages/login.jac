import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed. Password must be 8+ characters and not common.";
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "400px", margin: "2rem auto" }}>
        <h2>Welcome to Briefly</h2>
        <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={loading}
                style={{ padding: "0.5rem", fontSize: "1rem" }}
            />
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={loading}
                style={{ padding: "0.5rem", fontSize: "1rem" }}
            />
            {error and <p style={{ color: "red", margin: "0.5rem 0" }}>{error}</p>}
            <button
                onClick={lambda { signUp(); }}
                disabled={loading}
                style={{ padding: "0.5rem", cursor: "pointer" }}
            >
                {"Loading..." if loading else "Sign up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={loading}
                style={{ padding: "0.5rem", cursor: "pointer", backgroundColor: "#007bff", color: "white" }}
            >
                {"Loading..." if loading else "Log in"}
            </button>
        </div>
    </div>
}
