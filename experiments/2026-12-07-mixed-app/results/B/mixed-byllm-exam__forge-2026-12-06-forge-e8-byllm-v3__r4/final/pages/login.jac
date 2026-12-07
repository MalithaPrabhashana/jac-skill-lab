import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;

    nav = useNavigate();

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
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={dict(maxWidth="400px", margin="50px auto", padding="20px")}>
        <h2>Team Inbox</h2>
        <div style={dict(marginBottom="15px")}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", fontSize="14px")}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", fontSize="14px")}/>
        </div>
        <div style={dict(display="flex", gap="10px", marginBottom="15px")}>
            <button onClick={lambda { signUp(); }} disabled={isLoading} style={dict(flex="1", padding="10px", cursor="pointer")}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={isLoading} style={dict(flex="1", padding="10px", cursor="pointer")}>Log in</button>
        </div>
        {error and <p style={dict(color="red", fontSize="14px")}>{error}</p>}
    </div>
}
