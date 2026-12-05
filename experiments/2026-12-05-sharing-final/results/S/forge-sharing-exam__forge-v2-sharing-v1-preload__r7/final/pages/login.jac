import from "@jac/runtime" {
    jacSignup, jacLogin, SignupResult, useNavigate
}
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    nav = useNavigate();

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
        nav("/");
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        {<h1 style={{"textAlign": "center"}}>Sign Up</h1> if isSignup else <h1 style={{"textAlign": "center"}}>Log In</h1>}
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Username:</label>
            <input
                type="text"
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Password:</label>
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button
                onClick={lambda { isSignup = True; signUp(); }}
                style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#0066cc" if isSignup else "#ddd", "color": "white" if isSignup else "black", "border": "none", "borderRadius": "4px"}}
            >Sign Up</button>
            <button
                onClick={lambda { isSignup = False; logIn(); }}
                style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#0066cc" if not isSignup else "#ddd", "color": "white" if not isSignup else "black", "border": "none", "borderRadius": "4px"}}
            >Log In</button>
        </div>
    </div>
}
