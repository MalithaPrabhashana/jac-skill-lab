import from "@jac/runtime" {
    jacSignup, jacLogin, SignupResult, useNavigate
}

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <h1>Team Inbox</h1>
        <div>
            <h3>Username</h3>
            <input
                type="text"
                placeholder="username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
            />
            <h3>Password</h3>
            <input
                type="password"
                placeholder="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
            />
            {error and <p>{error}</p>}
            <div>
                <button onClick={lambda { signUp(); }}>Sign Up</button>
                <button onClick={lambda { logIn(); }}>Log In</button>
            </div>
        </div>
    </div>
}
