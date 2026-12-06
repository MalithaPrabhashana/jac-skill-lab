import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{
        maxWidth: "400px",
        margin: "2rem auto",
        padding: "2rem",
        backgroundColor: "white",
        borderRadius: "8px",
        boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
    }}>
        <h1 style={{ textAlign: "center", color: "#2c3e50" }}>📝 KeepNotes</h1>
        <p style={{ textAlign: "center", color: "#7f8c8d", marginBottom: "2rem" }}>
            {isSigningUp and "Create a new account"}
            {not isSigningUp and "Welcome back"}
        </p>

        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{
                width: "100%",
                padding: "0.75rem",
                marginBottom: "1rem",
                border: "1px solid #bdc3c7",
                borderRadius: "4px",
                fontSize: "1rem",
                boxSizing: "border-box"
            }}/>

        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{
                width: "100%",
                padding: "0.75rem",
                marginBottom: "1rem",
                border: "1px solid #bdc3c7",
                borderRadius: "4px",
                fontSize: "1rem",
                boxSizing: "border-box"
            }}/>

        {error and <p style={{
            color: "#e74c3c",
            marginBottom: "1rem",
            padding: "0.75rem",
            backgroundColor: "#fadbd8",
            borderRadius: "4px"
        }}>{error}</p>}

        <div style={{ display: "flex", gap: "1rem", marginBottom: "1rem" }}>
            <button onClick={lambda { signUp(); }}
                style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: (isSigningUp and "#3498db") or "#ecf0f1",
                    color: (isSigningUp and "white") or "#2c3e50",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem",
                    fontWeight: "bold"
                }}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{
                    flex: 1,
                    padding: "0.75rem",
                    backgroundColor: (not isSigningUp and "#27ae60") or "#ecf0f1",
                    color: (not isSigningUp and "white") or "#2c3e50",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem",
                    fontWeight: "bold"
                }}>
                Log in
            </button>
        </div>

        <p style={{
            textAlign: "center",
            color: "#7f8c8d",
            fontSize: "0.9rem",
            marginBottom: 0
        }}>
            {isSigningUp and "Have an account?"}
            {not isSigningUp and "New here?"}
            <button onClick={lambda { isSigningUp = not isSigningUp; error = ""; }}
                style={{
                    marginLeft: "0.5rem",
                    backgroundColor: "transparent",
                    border: "none",
                    color: "#3498db",
                    cursor: "pointer",
                    textDecoration: "underline",
                    fontSize: "0.9rem"
                }}>
                {isSigningUp and "Log in"}
                {not isSigningUp and "Sign up"}
            </button>
        </p>
    </div>
}
