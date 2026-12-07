import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", fontFamily: "system-ui" }}>
        <h1>📥 Inbox Share</h1>
        <div style={{ border: "1px solid #ddd", padding: "20px", borderRadius: "8px" }}>
            <h2>{isSignup if "Sign Up" else "Log In"}</h2>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            <input
                placeholder="Password (8+ chars)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            {error and <p style={{ color: "red" }}>{error}</p>}
            <button
                onClick={lambda { if isSignup { signUp(); } else { logIn(); } }}
                style={{ width: "100%", padding: "10px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", marginBottom: "10px" }}
            >
                {isSignup if "Sign Up" else "Log In"}
            </button>
            <button
                onClick={lambda { isSignup = not isSignup; error = ""; }}
                style={{ width: "100%", padding: "10px", backgroundColor: "#f0f0f0", border: "1px solid #ccc", borderRadius: "4px", cursor: "pointer" }}
            >
                {isSignup if "Back to Log In" else "Create Account"}
            </button>
        </div>
    </div>
}
