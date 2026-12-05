import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile();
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

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        error = "";
        if isSigningUp {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem"}}>
        <h1>Recipe Box</h1>
        <form onSubmit={handle_submit}>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem"}}/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem"}}/>
            </div>
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <button type="submit" onClick={lambda { isSigningUp = False; }}>Log in</button>
                <button type="submit" onClick={lambda { isSigningUp = True; }}>Sign up</button>
            </div>
        </form>
        {error and <p style={{"color": "red", "marginTop": "1rem"}}>{error}</p>}
    </div>
}
