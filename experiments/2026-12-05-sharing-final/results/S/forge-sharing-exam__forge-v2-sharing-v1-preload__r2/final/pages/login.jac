import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    nav = useNavigate();

    async def signUp {
        ok: bool = False;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after signup";
            return;
        }
        await ensure_profile(username);
        nav("/");
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
        nav("/");
    }

    <div>
        <h2>Login or Sign Up</h2>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
        </div>
        {error and <p>{error}</p>}
    </div>
}
