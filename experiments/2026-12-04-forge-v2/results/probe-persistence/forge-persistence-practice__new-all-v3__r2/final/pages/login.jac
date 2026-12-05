import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        isLoading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Invalid username or password";
            return;
        }
    }

    async def signUp {
        isLoading = True;
        error = "";
        if len(username.strip()) < 3 {
            error = "Username must be at least 3 characters";
            isLoading = False;
            return;
        }
        if len(password.strip()) < 8 {
            error = "Password must be at least 8 characters";
            isLoading = False;
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            isLoading = False;
            return;
        }
        await logIn();
    }

    <div style={{
        display: "flex",
        justifyContent: "center",
        alignItems: "center",
        minHeight: "100vh"
    }}>
        <div style={{
            border: "1px solid #ddd",
            borderRadius: "8px",
            padding: "40px",
            width: "100%",
            maxWidth: "400px"
        }}>
            <h2 style={{textAlign: "center", marginBottom: "30px"}}>📝 Keep Notes</h2>

            <div style={{marginBottom: "15px"}}>
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    disabled={isLoading}
                    style={{
                        width: "100%",
                        padding: "10px",
                        border: "1px solid #ccc",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>

            <div style={{marginBottom: "20px"}}>
                <input
                    placeholder="Password (min 8 characters)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    disabled={isLoading}
                    style={{
                        width: "100%",
                        padding: "10px",
                        border: "1px solid #ccc",
                        borderRadius: "4px",
                        boxSizing: "border-box"
                    }}
                />
            </div>

            {error and <p style={{color: "#d32f2f", marginBottom: "15px"}}>{error}</p>}

            <div style={{display: "flex", gap: "10px"}}>
                <button
                    onClick={lambda { signUp(); }}
                    disabled={isLoading}
                    style={{
                        flex: "1",
                        padding: "10px",
                        backgroundColor: "#1976d2",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer"
                    }}
                >
                    {"..." if isLoading else "Sign up"}
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    disabled={isLoading}
                    style={{
                        flex: "1",
                        padding: "10px",
                        backgroundColor: "#388e3c",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer"
                    }}
                >
                    {"..." if isLoading else "Log in"}
                </button>
            </div>
        </div>
    </div>
}
