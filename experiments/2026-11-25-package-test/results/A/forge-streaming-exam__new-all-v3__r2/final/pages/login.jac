import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{
        maxWidth: "400px",
        margin: "0 auto",
        paddingTop: "5rem"
    }}>
        <h2 style={{textAlign: "center"}}>📚 Study Helper</h2>
        <div style={{
            border: "1px solid #ddd",
            padding: "2rem",
            borderRadius: "8px",
            boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
        }}>
            <div style={{marginBottom: "1rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem"}}>Username</label>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>
            <div style={{marginBottom: "1.5rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem"}}>Password</label>
                <input
                    placeholder="Password (8+ characters)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>
            <div style={{display: "flex", gap: "1rem"}}>
                <button onClick={lambda { signUp(); }} style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: "#4CAF50",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem"
                }}>
                    Sign up
                </button>
                <button onClick={lambda { logIn(); }} style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: "#008CBA",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem"
                }}>
                    Log in
                </button>
            </div>
            {error and <p style={{color: "red", marginTop: "1rem"}}>{error}</p>}
        </div>
    </div>
}
