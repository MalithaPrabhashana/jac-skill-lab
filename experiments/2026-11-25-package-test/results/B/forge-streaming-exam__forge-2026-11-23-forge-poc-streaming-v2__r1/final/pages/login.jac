import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;
    has signUpOpacity: str = "1";
    has logInOpacity: str = "1";
    has signUpButtonText: str = "Sign Up";
    has logInButtonText: str = "Log In";

    async def logIn {
        if not username or not password {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
    }

    can with [isLoading] entry {
        if isLoading {
            signUpOpacity = "0.5";
            logInOpacity = "0.5";
            signUpButtonText = "Loading...";
            logInButtonText = "Loading...";
        } else {
            signUpOpacity = "1";
            logInOpacity = "1";
            signUpButtonText = "Sign Up";
            logInButtonText = "Log In";
        }
    }

    async def signUp {
        if not username or not password {
            error = "Please enter username and password";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed - username may already be taken";
            return;
        }
        await logIn();
    }

    <div style={{minHeight: "100vh", display: "flex", alignItems: "center", justifyContent: "center", backgroundColor: "#f3f4f6"}}>
        <div style={{backgroundColor: "white", padding: "2rem", borderRadius: "0.5rem", boxShadow: "0 1px 3px rgba(0,0,0,0.1)", width: "100%", maxWidth: "400px"}}>
            <h1 style={{margin: "0 0 1.5rem 0", fontSize: "2rem", fontWeight: "700", textAlign: "center"}}>StudyStream</h1>
            <p style={{margin: "0 0 2rem 0", textAlign: "center", color: "#6b7280", fontSize: "0.875rem"}}>Ask questions, get answers instantly with AI</p>

            <div style={{marginBottom: "1rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "500", fontSize: "0.875rem"}}>Username</label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    disabled={isLoading}
                    style={{width: "100%", padding: "0.5rem", border: "1px solid #d1d5db", borderRadius: "0.375rem", fontSize: "0.875rem", boxSizing: "border-box"}}
                />
            </div>

            <div style={{marginBottom: "1.5rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "500", fontSize: "0.875rem"}}>Password</label>
                <input
                    type="password"
                    placeholder="At least 8 characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    disabled={isLoading}
                    style={{width: "100%", padding: "0.5rem", border: "1px solid #d1d5db", borderRadius: "0.375rem", fontSize: "0.875rem", boxSizing: "border-box"}}
                />
            </div>

            {error and <div style={{color: "#dc2626", backgroundColor: "#fee2e2", padding: "0.75rem", borderRadius: "0.375rem", marginBottom: "1rem", fontSize: "0.875rem"}}>{error}</div>}

            <div style={{display: "flex", gap: "1rem", marginBottom: "1rem"}}>
                <button
                    onClick={lambda { signUp(); }}
                    disabled={isLoading}
                    style={{flex: "1", padding: "0.75rem", backgroundColor: "#3b82f6", color: "white", border: "none", borderRadius: "0.375rem", fontWeight: "500", cursor: "pointer", opacity: signUpOpacity}}
                >
                    {signUpButtonText}
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    disabled={isLoading}
                    style={{flex: "1", padding: "0.75rem", backgroundColor: "#10b981", color: "white", border: "none", borderRadius: "0.375rem", fontWeight: "500", cursor: "pointer", opacity: logInOpacity}}
                >
                    {logInButtonText}
                </button>
            </div>

            <p style={{margin: "0", textAlign: "center", color: "#6b7280", fontSize: "0.75rem"}}>This study helper is private - only you see your questions and answers</p>
        </div>
    </div>
}
