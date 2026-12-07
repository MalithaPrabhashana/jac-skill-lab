import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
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

    <div>
        <style>{".login-box { max-width: 300px; margin: 4rem auto; padding: 2rem; border: 1px solid #ccc; border-radius: 8px; } h1 { text-align: center; } input { display: block; width: 100%; margin: 1rem 0 0 0; padding: 0.5rem; box-sizing: border-box; } button { display: block; width: 100%; margin: 1rem 0 0 0; padding: 0.5rem; background: #333; color: white; border: none; cursor: pointer; } button:hover { background: #555; } .error { color: red; margin: 1rem 0 0 0; }"}</style>
        <div class="login-box">
            <h1>Bakery Feedback Log</h1>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
            {error and <p class="error">{error}</p>}
        </div>
    </div>
}
