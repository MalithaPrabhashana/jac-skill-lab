import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "react-router-dom" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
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

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px" }}>
        <h1>Bakery Feedback</h1>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); }}
            style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}/>
            <div style={{ display: "flex", gap: "10px" }}>
                <button type="button" onClick={lambda { signUp(); }}
                    style={{ flex: "1", padding: "10px", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Sign up
                </button>
                <button type="button" onClick={lambda { logIn(); }}
                    style={{ flex: "1", padding: "10px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Log in
                </button>
            </div>
            {error and <p style={{ color: "#dc3545", marginTop: "10px" }}>{error}</p>}
        </form>
    </div>
}
