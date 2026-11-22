import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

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
            error = "Sign up failed. Use 8+ characters and a less common password.";
            return;
        }
        await logIn();
    }

    <div style={{maxWidth: "360px", margin: "80px auto", fontFamily: "sans-serif"}}>
        <h1>Linked Notes</h1>
        <p>Sign up or log in to write and link your notes.</p>
        <div style={{display: "flex", flexDirection: "column", gap: "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <div style={{display: "flex", gap: "8px"}}>
                <button onClick={lambda { logIn(); }}>Log in</button>
                <button onClick={lambda { signUp(); }}>Sign up</button>
            </div>
            {error and <p style={{color: "crimson"}}>{error}</p>}
        </div>
    </div>
}
