import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }
import from store { ensure_profile }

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
        await ensure_profile(username);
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
        <h1>Recipe Box</h1>
        <div style={{ border: "1px solid #ddd", padding: "20px", borderRadius: "8px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "15px", boxSizing: "border-box" }}/>
            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}
            <button onClick={lambda { signUp(); }} style={{ width: "100%", padding: "10px", marginBottom: "10px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ width: "100%", padding: "10px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Log in</button>
        </div>
    </div>
}
