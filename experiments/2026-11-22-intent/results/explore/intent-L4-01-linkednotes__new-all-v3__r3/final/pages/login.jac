import from "@jac/runtime" { useNavigate, jacSignup, jacLogin, SignupResult }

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
            error = "Login failed. Check your username and password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Password must be 8+ characters and not too common.";
            return;
        }
        await logIn();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if mode == "login" {
            await logIn();
        } else {
            await signUp();
        }
    }

    <div style={{maxWidth: "320px", margin: "80px auto"}}>
        <h1>Linked Notes</h1>
        <form onSubmit={submit} style={{display: "flex", flexDirection: "column", gap: "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button type="submit">{"Log in" if mode == "login" else "Sign up"}</button>
        </form>
        {error and <p style={{color: "red"}}>{error}</p>}
        <p>
            {"Need an account? " if mode == "login" else "Already have an account? "}
            <button onClick={lambda { mode = "signup" if mode == "login" else "login"; error = ""; }}>
                {"Sign up" if mode == "login" else "Log in"}
            </button>
        </p>
    </div>
}
