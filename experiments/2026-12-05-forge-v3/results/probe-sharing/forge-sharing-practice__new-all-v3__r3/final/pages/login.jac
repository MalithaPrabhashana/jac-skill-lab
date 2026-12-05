import from "@jac/runtime" {
    jacSignup, jacLogin, SignupResult
}

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has confirmPassword: str = "";
    has error: str = "";
    has isSigningUp: bool = False;
    has isLoading: bool = False;

    async def handleSignUp {
        isLoading = True;
        error = "";

        if not username or not password or not confirmPassword {
            error = "All fields are required";
            isLoading = False;
            return;
        }

        if password != confirmPassword {
            error = "Passwords do not match";
            isLoading = False;
            return;
        }

        if len(password) < 8 {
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

        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Sign up succeeded but login failed";
            isLoading = False;
            return;
        }

        isLoading = False;
    }

    async def handleLogIn {
        isLoading = True;
        error = "";

        if not username or not password {
            error = "Username and password are required";
            isLoading = False;
            return;
        }

        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Invalid username or password";
            isLoading = False;
            return;
        }

        isLoading = False;
    }

    <div style={{
        maxWidth: "400px",
        margin: "2rem auto",
        padding: "2rem",
        border: "1px solid #ddd",
        borderRadius: "8px",
        boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
    }}>
        <h1 style={{textAlign: "center"}}>📄 MyDocs</h1>

        <div style={{marginBottom: "1.5rem"}}>
            <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                Username
            </label>
            <input
                type="text"
                placeholder="Choose a username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{
                    width: "100%",
                    padding: "0.75rem",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    fontSize: "1rem",
                    boxSizing: "border-box"
                }}
                disabled={isLoading}
            />
        </div>

        <div style={{marginBottom: "1.5rem"}}>
            <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                Password
            </label>
            <input
                type="password"
                placeholder="Enter password (min 8 chars)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{
                    width: "100%",
                    padding: "0.75rem",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    fontSize: "1rem",
                    boxSizing: "border-box"
                }}
                disabled={isLoading}
            />
        </div>

        {isSigningUp and <div style={{marginBottom: "1.5rem"}}>
            <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                Confirm Password
            </label>
            <input
                type="password"
                placeholder="Confirm password"
                value={confirmPassword}
                onChange={lambda (e: ChangeEvent) { confirmPassword = e.target.value; }}
                style={{
                    width: "100%",
                    padding: "0.75rem",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    fontSize: "1rem",
                    boxSizing: "border-box"
                }}
                disabled={isLoading}
            />
        </div>}

        {error and <div style={{
            marginBottom: "1rem",
            padding: "0.75rem",
            backgroundColor: "#f8d7da",
            color: "#721c24",
            borderRadius: "4px",
            border: "1px solid #f5c6cb"
        }}>
            {error}
        </div>}

        <div style={{display: "flex", gap: "0.5rem", marginBottom: "1rem"}}>
            <button
                onClick={lambda { handleLogIn(); }}
                style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: "#007bff",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem",
                    fontWeight: "bold"
                }}
                disabled={isLoading}
            >
                {isLoading and "..."}
                {not isLoading and "Log in"}
            </button>
            <button
                onClick={lambda { isSigningUp = not isSigningUp; error = ""; }}
                style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: "#6c757d",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem",
                    fontWeight: "bold"
                }}
                disabled={isLoading}
            >
                {isSigningUp and "Sign up"}
                {not isSigningUp and "or Sign up"}
            </button>
        </div>
    </div>
}
