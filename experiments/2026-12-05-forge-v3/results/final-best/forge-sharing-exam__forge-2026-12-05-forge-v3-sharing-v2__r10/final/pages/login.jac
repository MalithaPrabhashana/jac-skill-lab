import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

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

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"padding": "2rem", "maxWidth": "400px", "margin": "auto"}}>
        <h1>Recipe Box</h1>
        <div>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <div style={{"marginTop": "1rem"}}>
                <button onClick={lambda { signUp(); }} style={{"marginRight": "0.5rem"}}>Sign up</button>
                <button onClick={lambda { logIn(); }}>Log in</button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </div>
    </div>
}
