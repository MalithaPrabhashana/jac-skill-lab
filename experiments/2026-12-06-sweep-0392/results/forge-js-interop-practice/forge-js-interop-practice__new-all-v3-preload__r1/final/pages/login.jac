import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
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
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={dict(padding="40px", maxWidth="400px", margin="0 auto", marginTop="100px")}>
        <h1 style={dict(textAlign="center")}>Workout Log</h1>
        <div style={dict(display="flex", flexDirection="column", gap="12px")}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(padding="10px", border="1px solid #ccc", borderRadius="4px", fontSize="14px")}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(padding="10px", border="1px solid #ccc", borderRadius="4px", fontSize="14px")}/>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={dict(padding="10px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="14px")}>
                {"Loading..." if isLoading else "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={dict(padding="10px", backgroundColor="#2196F3", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="14px")}>
                {"Loading..." if isLoading else "Log in"}
            </button>
        </div>
        {error and <p style={dict(color="red", marginTop="12px", textAlign="center")}>{error}</p>}
    </div>
}
