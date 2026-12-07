import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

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

    <div style={{ maxWidth: "400px", margin: "50px auto", fontFamily: "system-ui" }}>
        <h1 style={{ textAlign: "center", marginBottom: "30px" }}>Briefly</h1>
        <div style={{ border: "1px solid #ddd", padding: "30px", borderRadius: "8px" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "15px", borderRadius: "4px", border: "1px solid #ccc", boxSizing: "border-box" }}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{ width: "100%", padding: "10px", marginBottom: "20px", borderRadius: "4px", border: "1px solid #ccc", boxSizing: "border-box" }}
            />
            <button
                onClick={lambda {
                    if isSignUp { signUp(); }
                    else { logIn(); }
                }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", backgroundColor: "#000", color: "#fff", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "16px" }}
            >
                {isSignUp and "Sign up" or "Log in"}
            </button>
            <button
                onClick={lambda { isSignUp = not isSignUp; error = ""; }}
                style={{ width: "100%", padding: "10px", backgroundColor: "transparent", border: "1px solid #ccc", borderRadius: "4px", cursor: "pointer" }}
            >
                {isSignUp and "Already have an account? Log in" or "New user? Sign up"}
            </button>
            {error and <p style={{ color: "red", marginTop: "15px", textAlign: "center" }}>{error}</p>}
        </div>
    </div>
}
