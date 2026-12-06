import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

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

    async def handleSubmit {
        error = "";
        if not username.strip() {
            error = "Username required";
            return;
        }
        if not password.strip() {
            error = "Password required";
            return;
        }
        if isSignUp { await signUp(); }
        else { await logIn(); }
    }

    title: str = "Log In";
    buttonText: str = "Log In";
    toggleText: str = "No account? Sign up";
    if isSignUp {
        title = "Sign Up";
        buttonText = "Sign Up";
        toggleText = "Already have an account? Log in";
    }

    <div style={{ maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ccc", borderRadius: "8px" }}>
        <h2>{title}</h2>
        <div style={{ marginBottom: "15px" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box" }}
            />
        </div>
        {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}
        <button
            onClick={lambda { handleSubmit(); }}
            style={{ width: "100%", padding: "10px", marginBottom: "10px", cursor: "pointer" }}
        >
            {buttonText}
        </button>
        <button
            onClick={lambda { isSignUp = not isSignUp; error = ""; }}
            style={{ width: "100%", padding: "10px", background: "#f0f0f0", cursor: "pointer" }}
        >
            {toggleText}
        </button>
    </div>
}
