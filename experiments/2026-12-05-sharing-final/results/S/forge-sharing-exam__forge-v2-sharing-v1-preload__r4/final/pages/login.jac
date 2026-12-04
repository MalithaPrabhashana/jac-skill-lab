import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
        username = "";
        password = "";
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

    <div style={{ maxWidth: "400px", margin: "5rem auto", backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
        <h1>{"Sign Up" if isSignUp else "Log In"}</h1>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{ width: "100%", padding: "0.5rem", marginBottom: "1rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
        />
        <input
            placeholder="Password (min 8 chars)"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{ width: "100%", padding: "0.5rem", marginBottom: "1rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
        />
        {error and <p style={{ color: "#e74c3c", marginBottom: "1rem" }}>{error}</p>}
        <button
            onClick={lambda { if isSignUp { signUp(); } else { logIn(); } }}
            style={{ width: "100%", padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold", marginBottom: "0.5rem" }}
        >
            {"Sign Up" if isSignUp else "Log In"}
        </button>
        <button
            onClick={lambda { isSignUp = not isSignUp; error = ""; }}
            style={{ width: "100%", padding: "0.75rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
        >
            {"Have an account? Log In" if isSignUp else "Need an account? Sign Up"}
        </button>
    </div>
}
