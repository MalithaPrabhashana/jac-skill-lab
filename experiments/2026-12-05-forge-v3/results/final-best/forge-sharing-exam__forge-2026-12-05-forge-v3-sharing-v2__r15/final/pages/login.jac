import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
        nav("/");
    }

    async def signUp {
        if len(username.strip()) == 0 {
            error = "Username required";
            return;
        }
        if len(password.strip()) < 8 {
            error = "Password must be at least 8 characters";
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
        <h1>Recipe Box</h1>
        <div style={{ border: "1px solid #ddd", padding: "20px", borderRadius: "8px" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            {error and <p style={{ color: "#cc0000", marginBottom: "10px" }}>{error}</p>}
            <div style={{ display: "flex", gap: "10px" }}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{ flex: 1, padding: "10px", cursor: "pointer", backgroundColor: "#666", color: "white", border: "none", borderRadius: "4px" }}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
