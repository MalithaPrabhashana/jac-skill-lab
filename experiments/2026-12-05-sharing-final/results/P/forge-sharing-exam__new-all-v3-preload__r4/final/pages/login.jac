import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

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

    <div style={{"fontFamily": "sans-serif", "maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h1>{"Sign Up" if isSignUp else "Log In"}</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        <button onClick={lambda { if isSignUp { signUp(); } else { logIn(); } }}
            style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
            {"Sign Up" if isSignUp else "Log In"}
        </button>
        <button onClick={lambda { isSignUp = not isSignUp; error = ""; }}
            style={{"display": "block", "width": "100%", "padding": "10px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>
            {"Already have an account?" if isSignUp else "Need an account?"}
        </button>
        {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
    </div>
}
