import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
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
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            isLoading = False;
            return;
        }
        await logIn();
    }

    <div style={{ maxWidth: "300px", margin: "50px auto" }}>
        <h1>Journal</h1>
        <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={isLoading}
                style={{ padding: "8px", fontSize: "16px" }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={isLoading}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { signUp(); } }}
                style={{ padding: "8px", fontSize: "16px" }}/>
            {error and <p style={{ color: "#d32f2f", margin: "0" }}>{error}</p>}
            <button onClick={lambda { signUp(); }} disabled={isLoading} style={{ padding: "8px", cursor: "pointer" }}>
                {"Loading..." if isLoading else "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading} style={{ padding: "8px", cursor: "pointer" }}>
                {"Loading..." if isLoading else "Log in"}
            </button>
        </div>
    </div>
}
