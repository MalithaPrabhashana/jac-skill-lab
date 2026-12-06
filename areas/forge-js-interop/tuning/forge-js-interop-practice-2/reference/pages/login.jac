import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def log_in {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        localStorage.setItem("currentUser", username.strip());
        nav("/journal");
    }

    async def sign_up {
        made: SignupResult | None = None;
        ok: bool = False;
        made = await jacSignup(username, password);
        if made is None or not made.success {
            error = "Sign up failed";
            return;
        }
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        localStorage.setItem("currentUser", username.strip());
        nav("/journal");
    }

    <div>
        <h1>Sign in</h1>
        <input
            value={username}
            placeholder="Username"
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            type="password"
            value={password}
            placeholder="Password"
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <button onClick={lambda { log_in(); }}>Log in</button>
        <button onClick={lambda { sign_up(); }}>Sign up</button>
        {<p>{error}</p> if error else None}
    </div>
}
