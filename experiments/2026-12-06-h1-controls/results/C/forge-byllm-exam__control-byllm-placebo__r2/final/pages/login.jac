import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Try a different username or longer password (8+ chars).";
            return;
        }
        await logIn();
    }

    <div style={{maxWidth: "400px", margin: "60px auto"}}>
        <h1>Customer Feedback Analyzer</h1>
        <p>Log in to track and analyze customer feedback.</p>

        <div style={{border: "1px solid #ddd", padding: "20px", borderRadius: "8px", backgroundColor: "#fff"}}>
            <div style={{marginBottom: "12px"}}>
                <label style={{display: "block", marginBottom: "4px", fontWeight: "bold"}}>
                    Username
                </label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    style={{width: "100%", padding: "8px", border: "1px solid #ccc", borderRadius: "4px", fontSize: "14px", boxSizing: "border-box"}}
                />
            </div>

            <div style={{marginBottom: "16px"}}>
                <label style={{display: "block", marginBottom: "4px", fontWeight: "bold"}}>
                    Password
                </label>
                <input
                    type="password"
                    placeholder="8+ characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    style={{width: "100%", padding: "8px", border: "1px solid #ccc", borderRadius: "4px", fontSize: "14px", boxSizing: "border-box"}}
                />
            </div>

            {error and <p style={{color: "#d32f2f", marginBottom: "16px", fontSize: "14px"}}>{error}</p>}

            <div style={{display: "flex", gap: "10px"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{flex: 1, padding: "10px", backgroundColor: "#2196F3", color: "#fff", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold"}}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{flex: 1, padding: "10px", backgroundColor: "#666", color: "#fff", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold"}}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
