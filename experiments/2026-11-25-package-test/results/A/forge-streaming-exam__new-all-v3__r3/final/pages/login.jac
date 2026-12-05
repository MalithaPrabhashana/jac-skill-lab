import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "react" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() { nav("/"); }
    }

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
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after signup";
            return;
        }
        nav("/");
    }

    <div style={{
        minHeight: "100vh",
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        backgroundColor: "#f5f5f5"
    }}>
        <div style={{
            backgroundColor: "white",
            padding: "2rem",
            borderRadius: "8px",
            boxShadow: "0 2px 8px rgba(0,0,0,0.1)",
            width: "100%",
            maxWidth: "400px"
        }}>
            <h1 style={{ textAlign: "center", color: "#2c3e50", marginBottom: "2rem" }}>
                Study Helper
            </h1>
            <div style={{ marginBottom: "1rem" }}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        marginBottom: "1rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        boxSizing: "border-box"
                    }}/>
                <input placeholder="Password (8+ chars)" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        marginBottom: "1rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        boxSizing: "border-box"
                    }}/>
            </div>
            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem" }}>{error}</p>}
            <div style={{ display: "flex", gap: "0.5rem" }}>
                <button onClick={lambda { signUp(); }}
                    style={{
                        flex: 1,
                        backgroundColor: "#27ae60",
                        color: "white",
                        border: "none",
                        padding: "0.75rem",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem",
                        fontWeight: "bold"
                    }}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }}
                    style={{
                        flex: 1,
                        backgroundColor: "#3498db",
                        color: "white",
                        border: "none",
                        padding: "0.75rem",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem",
                        fontWeight: "bold"
                    }}>
                    Log in
                </button>
            </div>
        </div>
    </div>
}
