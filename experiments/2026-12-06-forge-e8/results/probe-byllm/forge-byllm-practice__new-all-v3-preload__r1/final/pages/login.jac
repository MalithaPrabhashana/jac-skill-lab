import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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

    <div style={{ maxWidth: "400px", margin: "5rem auto", padding: "2rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
        <h1 style={{ textAlign: "center", color: "#2c3e50" }}>Briefly</h1>
        <p style={{ textAlign: "center", color: "#7f8c8d", marginBottom: "2rem" }}>Summarize, organize, and review your documents</p>

        <div style={{ marginBottom: "1rem" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", border: "1px solid #bdc3c7", borderRadius: "4px", boxSizing: "border-box" }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { logIn(); } }}/>
        </div>

        <div style={{ marginBottom: "1rem" }}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", border: "1px solid #bdc3c7", borderRadius: "4px", boxSizing: "border-box" }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { logIn(); } }}/>
        </div>

        {error and <p style={{ color: "#e74c3c", marginBottom: "1rem" }}>{error}</p>}

        <button onClick={lambda { signUp(); }} style={{ width: "100%", padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", marginBottom: "0.5rem" }}>
            Sign up
        </button>
        <button onClick={lambda { logIn(); }} style={{ width: "100%", padding: "0.75rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
            Log in
        </button>
    </div>
}
