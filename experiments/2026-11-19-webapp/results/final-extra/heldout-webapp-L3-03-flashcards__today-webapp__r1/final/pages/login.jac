import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error_msg: str = "";

    nav = useNavigate();

    async def do_login {
        ok: bool = False;
        try {
            ok = await jacLogin(username, password);
        } except Exception {
            ok = False;
        }
        if ok {
            error_msg = "";
            nav("/decks");
        } else {
            error_msg = "Login failed";
        }
    }

    async def do_signup {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        try {
            signup_result = await jacSignup(username, password);
            if signup_result is None or not signup_result.success {
                error_msg = "Login failed";
                return;
            }
            login_ok = await jacLogin(username, password);
            if login_ok {
                error_msg = "";
                nav("/decks");
            } else {
                error_msg = "Login failed";
            }
        } except Exception {
            error_msg = "Login failed";
        }
    }

    <div>
        <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <button onClick={do_login}>Log in</button>
        <button onClick={do_signup}>Sign up</button>
        <p>{error_msg}</p>
    </div>
}
