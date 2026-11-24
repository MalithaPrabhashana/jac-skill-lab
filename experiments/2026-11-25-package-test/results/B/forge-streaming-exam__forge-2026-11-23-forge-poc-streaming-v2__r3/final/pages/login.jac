import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

    nav = useNavigate();
    if jacIsLoggedIn() { nav("/"); }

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

    <div style={{"maxWidth": "400px", "margin": "4rem auto"}}>
        <h1>StudyStream</h1>
        <div style={{"backgroundColor": "#f5f5f5", "padding": "2rem", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}
            <button onClick={lambda { isSignUp = True; signUp(); }}
                style={{"display": "block", "width": "100%", "padding": "0.75rem", "marginBottom": "0.5rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                Sign up
            </button>
            <button onClick={lambda { isSignUp = False; logIn(); }}
                style={{"display": "block", "width": "100%", "padding": "0.75rem", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                Log in
            </button>
        </div>
    </div>
}
