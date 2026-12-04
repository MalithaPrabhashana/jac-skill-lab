import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{ maxWidth: "400px", margin: "50px auto" }}>
        <h1>📄 Shared Docs</h1>
        <div style={{ padding: "20px", border: "1px solid #ddd", borderRadius: "8px" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", borderRadius: "4px", border: "1px solid #ccc" }}
            />
            <input
                placeholder="Password (min 8 chars)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "15px", borderRadius: "4px", border: "1px solid #ccc" }}
            />
            <button
                onClick={lambda { if isSignUp { signUp(); } else { logIn(); } }}
                style={{ width: "100%", padding: "10px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", marginBottom: "10px" }}
            >
                {isSignUp and "Sign up" or "Log in"}
            </button>
            <button
                onClick={lambda { isSignUp = not isSignUp; error = ""; }}
                style={{ width: "100%", padding: "10px", backgroundColor: "#f0f0f0", border: "1px solid #ccc", borderRadius: "4px", cursor: "pointer" }}
            >
                {isSignUp and "Have an account? Log in" or "New user? Sign up"}
            </button>
            {error and <p style={{ color: "red", marginTop: "15px" }}>{error}</p>}
        </div>
    </div>
}
