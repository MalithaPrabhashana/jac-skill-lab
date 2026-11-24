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

    async def handleSubmit {
        if isSignUp {
            await signUp();
        } else {
            await logIn();
        }
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "2rem", "border": "1px solid #dee2e6", "borderRadius": "8px", "boxShadow": "0 0.125rem 0.25rem rgba(0,0,0,0.075)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>Study Helper</h1>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "500"}}>Username</label>
            <input placeholder="Enter username" value={username} type="text"
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #dee2e6", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "500"}}>Password</label>
            <input placeholder="Enter password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #dee2e6", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}/>
        </div>
        <button onClick={lambda { handleSubmit(); }} style={{"width": "100%", "padding": "0.75rem", "marginBottom": "0.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "500", "cursor": "pointer"}}>
            {isSignUp and "Sign up"}
            {not isSignUp and "Log in"}
        </button>
        <button onClick={lambda { isSignUp = not isSignUp; }} style={{"width": "100%", "padding": "0.75rem", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}>
            {isSignUp and "Already have an account?"}
            {not isSignUp and "Need an account?"}
        </button>
        {error and <p style={{"color": "#dc3545", "marginTop": "1rem", "textAlign": "center"}}>{error}</p>}
    </div>
}
