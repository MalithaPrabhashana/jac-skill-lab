import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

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
            error = "Login after signup failed";
            return;
        }
        await ensure_profile(username);
        nav("/");
    }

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

    <div style={{maxWidth: "400px", marginTop: "50px", marginLeft: "auto", marginRight: "auto", marginBottom: "50px"}}>
        <h1>🍳 Recipe Box</h1>
        <div style={{border: "1px solid #ddd", padding: "20px", borderRadius: "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}/>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{width: "100%", padding: "8px", marginBottom: "15px", boxSizing: "border-box"}}/>
            <button onClick={lambda { signUp(); }}
                style={{width: "100%", padding: "10px", marginBottom: "10px", background: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{width: "100%", padding: "10px", background: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>
                Log in
            </button>
            {error and <p style={{color: "red", marginTop: "10px"}}>{error}</p>}
        </div>
    </div>
}
