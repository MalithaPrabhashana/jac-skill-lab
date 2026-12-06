import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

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

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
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
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after sign up";
            isLoading = False;
            return;
        }
        isLoading = False;
        nav("/");
    }

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            isLoading = False;
            return;
        }
        isLoading = False;
        nav("/");
    }

    <div style={{"maxWidth": "300px"}}>
        <h1>Text Summarizer</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={isLoading}
                style={{"padding": "8px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={isLoading}
                style={{"padding": "8px"}}/>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{"padding": "10px", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{"padding": "10px", "cursor": "pointer"}}>Log in</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
