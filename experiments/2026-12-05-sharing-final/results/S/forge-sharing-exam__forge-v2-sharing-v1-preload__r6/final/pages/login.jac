import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username.strip(), password.strip());
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username.strip());
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username.strip(), password.strip());
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await ensure_profile(username.strip());
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h2>Recipe Box</h2>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px"}}>Log in</button>
        </div>
    </div>
}
