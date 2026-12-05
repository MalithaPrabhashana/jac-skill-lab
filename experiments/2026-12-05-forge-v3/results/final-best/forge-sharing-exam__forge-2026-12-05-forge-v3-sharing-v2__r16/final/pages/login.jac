import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def sign_up {
        loading = True;
        error = "";
        if len(username.strip()) < 3 {
            error = "Username must be at least 3 characters";
            loading = False;
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password);
        if res is None or not res.success {
            error = "Sign up failed. Username may already exist.";
            loading = False;
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username.strip(), password);
        if not ok {
            error = "Login failed after sign up";
            loading = False;
            return;
        }
        await ensure_profile(username.strip());
        loading = False;
    }

    async def log_in {
        loading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username.strip(), password);
        if not ok {
            error = "Login failed";
            loading = False;
            return;
        }
        await ensure_profile(username.strip());
        loading = False;
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ddd", borderRadius: "8px" }}>
        <h1>Recipe Box</h1>
        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Username</label>
            <input type="text" placeholder="Enter username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={loading}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Password</label>
            <input type="password" placeholder="Enter password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={loading}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}/>
        </div>
        {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}
        <div style={{ display: "flex", gap: "10px" }}>
            <button onClick={lambda { sign_up(); }} disabled={loading}
                style={{ flex: 1, padding: "10px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                {<>"Loading..."</> if loading else <>Sign Up</>}
            </button>
            <button onClick={lambda { log_in(); }} disabled={loading}
                style={{ flex: 1, padding: "10px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                {<>"Loading..."</> if loading else <>Log In</>}
            </button>
        </div>
    </div>
}
