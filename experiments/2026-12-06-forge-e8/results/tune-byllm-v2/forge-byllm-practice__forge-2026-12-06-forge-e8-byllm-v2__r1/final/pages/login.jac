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
            error = "Login failed";
            return;
        }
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

    <div style={{ maxWidth: "400px", margin: "2rem auto", padding: "1rem" }}>
        <h1>📋 Briefly</h1>
        <p>Paste long text. Get short summaries.</p>
        <div style={{ display: "flex", flexDirection: "column", gap: "0.5rem" }}>
            <input
                placeholder="Username"
                value={username}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "0.5rem", fontSize: "1rem" }}
            />
            <input
                placeholder="Password (8+ chars)"
                type="password"
                value={password}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "0.5rem", fontSize: "1rem" }}
            />
            <div style={{ display: "flex", gap: "0.5rem" }}>
                <button
                    onClick={lambda { signUp(); }}
                    disabled={loading}
                    style={{ flex: "1", padding: "0.5rem", cursor: "pointer" }}
                >
                    {loading and "..." or "Sign up"}
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    disabled={loading}
                    style={{ flex: "1", padding: "0.5rem", cursor: "pointer" }}
                >
                    {loading and "..." or "Log in"}
                </button>
            </div>
            {error and <p style={{ color: "red" }}>{error}</p>}
        </div>
    </div>
}
