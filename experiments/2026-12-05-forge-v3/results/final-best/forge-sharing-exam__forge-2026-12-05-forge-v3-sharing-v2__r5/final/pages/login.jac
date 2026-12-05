import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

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

    login_class: str = "btn";
    if mode == "login" { login_class = "btn btn-primary"; } else { login_class = "btn btn-outline"; }
    signup_class: str = "btn";
    if mode == "signup" { signup_class = "btn btn-success"; } else { signup_class = "btn btn-outline"; }
    submit_class: str = "btn";
    if mode == "signup" { submit_class = "btn btn-success"; } else { submit_class = "btn btn-primary"; }
    button_text: str = "Log In";
    if mode == "signup" { button_text = "Sign Up"; }

    <div className="login-container">
        <div className="login-box">
            <h1 className="login-title">📖 Recipe Box</h1>
            <div className="mode-tabs">
                <button className={login_class} onClick={lambda { mode = "login"; error = ""; }}>
                    Log In
                </button>
                <button className={signup_class} onClick={lambda { mode = "signup"; error = ""; }}>
                    Sign Up
                </button>
            </div>
            <div className="login-form">
                <input
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    className="form-input"/>
                <input
                    placeholder="Password (8+ characters)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    className="form-input"/>
                {error and <p className="error-message">{error}</p>}
                <button className={submit_class} onClick={lambda { if mode == "signup" { signUp(); } else { logIn(); } }}>
                    {button_text}
                </button>
            </div>
        </div>
    </div>
}
