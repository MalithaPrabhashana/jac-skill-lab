import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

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

    <div>
        <h1>Journal</h1>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }} disabled={isLoading}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}>Log in</button>
        </div>
        {error and <p>{error}</p>}
    </div>
}
