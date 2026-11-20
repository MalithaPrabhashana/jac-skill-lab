"""Login / signup page."""

import from "@jac/runtime" { jacLogin, jacSignup, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error_message: str = "";

    nav = useNavigate();

    async def handle_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            error_message = "";
            nav("/notes");
        } else {
            error_message = "Login failed";
        }
    }

    async def handle_signup {
        signup_result: SignupResult | None = None;
        login_ok: bool = False;
        signup_result = await jacSignup(username, password);
        if not signup_result.success {
            error_message = "Login failed";
            return;
        }
        login_ok = await jacLogin(username, password);
        if login_ok {
            error_message = "";
            nav("/notes");
        } else {
            error_message = "Login failed";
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
        <button onClick={handle_login}>Log in</button>
        <button onClick={handle_signup}>Sign up</button>
        {<p>{error_message}</p> if error_message else None}
    </div>
}
