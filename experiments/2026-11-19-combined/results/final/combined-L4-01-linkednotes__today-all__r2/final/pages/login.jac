import from "@jac/runtime" { jacLogin, jacSignup, useNavigate, SignupResult }

def:pub LoginPage() -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    def handle_username_change(e: ChangeEvent) {
        username = e.target.value;
    }

    def handle_password_change(e: ChangeEvent) {
        password = e.target.value;
    }

    async def handle_login() {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    async def handle_signup() {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        signup_result = await jacSignup(username, password);
        if not signup_result.success {
            error = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    <div>
        <input placeholder="Username" value={username} onChange={handle_username_change} />
        <input type="password" placeholder="Password" value={password} onChange={handle_password_change} />
        <button onClick={handle_login}>Log in</button>
        <button onClick={handle_signup}>Sign up</button>
        {if error != "" { <p>{error}</p> }}
    </div>
}
