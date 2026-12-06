import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px" }}>
        <h1 style={{ textAlign: "center" }}>📋 Briefly</h1>
        <p style={{ textAlign: "center", color: "#666" }}>Summarize text with AI</p>

        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}>
            <div style={{ marginBottom: "15px" }}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{ width: "100%", padding: "10px", fontSize: "16px", boxSizing: "border-box" }}
                />
            </div>
            <div style={{ marginBottom: "20px" }}>
                <input
                    placeholder="Password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{ width: "100%", padding: "10px", fontSize: "16px", boxSizing: "border-box" }}
                />
            </div>

            {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}

            <div style={{ display: "flex", gap: "10px" }}>
                <button
                    type="button"
                    onClick={lambda { signUp(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer" }}
                >
                    Sign Up
                </button>
                <button
                    type="button"
                    onClick={lambda { logIn(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer" }}
                >
                    Log In
                </button>
            </div>
        </form>
    </div>
}
