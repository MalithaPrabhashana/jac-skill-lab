import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

glob current_username: str = "";

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        current_username = username;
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

    <div style={dict(maxWidth="400px", margin="50px auto")}>
        <h1>Team Inbox</h1>
        <div style={dict(marginBottom="20px")}>
            <label>Username: </label>
            <input type="text" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                placeholder="Enter username"
                style={dict(width="100%", padding="8px", marginTop="5px", boxSizing="border-box")}/>
        </div>
        <div style={dict(marginBottom="20px")}>
            <label>Password: </label>
            <input type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                placeholder="Enter password (min 8 chars)"
                style={dict(width="100%", padding="8px", marginTop="5px", boxSizing="border-box")}/>
        </div>
        <div style={dict(marginBottom="20px")}>
            <button onClick={lambda { signUp(); }}
                style={dict(marginRight="10px", padding="10px 20px")}>Sign up</button>
            <button onClick={lambda { logIn(); }}
                style={dict(padding="10px 20px")}>Log in</button>
        </div>
        {error and <p style={dict(color="red")}>{error}</p>}
    </div>
}
