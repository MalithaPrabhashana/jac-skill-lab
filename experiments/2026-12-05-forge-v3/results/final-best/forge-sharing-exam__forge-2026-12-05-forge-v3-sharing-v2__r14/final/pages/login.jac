import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def signUp {
        if len(username.strip()) == 0 or len(password.strip()) == 0 {
            error = "Username and password required";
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

    <div style={{ maxWidth: "400px", margin: "50px auto" }}>
        <h1>Recipe Box</h1>
        <div style={{ marginBottom: "20px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
            {error and <p style={{ color: "red" }}>{error}</p>}
        </div>
        <div style={{ display: "flex", gap: "10px" }}>
            <button onClick={lambda { signUp(); }} style={{ flex: 1, padding: "10px" }}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{ flex: 1, padding: "10px" }}>Log in</button>
        </div>
    </div>
}
