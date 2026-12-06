import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def logIn {
        error = "";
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
        error = "";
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
        <h1>📄 SharedDocs</h1>

        <div>
            <label>Username</label>
            <input
                type="text"
                placeholder="Enter username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            />
        </div>

        <div>
            <label>Password</label>
            <input
                type="password"
                placeholder="Enter password (min 8 chars)"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            />
        </div>

        {error and <div>
            {error}
        </div>}

        <div>
            <button
                onClick={lambda { signUp(); }}
            >
                Sign Up
            </button>
            <button
                onClick={lambda { logIn(); }}
            >
                Log In
            </button>
        </div>
    </div>
}
