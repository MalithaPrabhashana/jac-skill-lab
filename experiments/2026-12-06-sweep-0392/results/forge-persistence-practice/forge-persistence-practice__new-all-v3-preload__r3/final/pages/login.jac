import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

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

    <div style={{"minHeight": "100vh", "background": "#f5f5f5", "display": "flex", "alignItems": "center", "justifyContent": "center"}}>
        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "marginBottom": "1.5rem", "color": "#333"}}>
                {<>"Create Account"</> if isSignup else <>"Log In"</>}
            </h1>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}/>
            </div>
            <div style={{"marginBottom": "1.5rem"}}>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}/>
            </div>
            <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
                <button onClick={lambda { if isSignup { signUp(); } else { logIn(); } }}
                    style={{"flex": "1", "padding": "0.75rem", "background": "#5cb85c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"}}>
                    {<>"Sign up"</> if isSignup else <>"Log in"</>}
                </button>
                <button onClick={lambda { isSignup = not isSignup; error = ""; }}
                    style={{"flex": "1", "padding": "0.75rem", "background": "#0275d8", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"}}>
                    {<>"Log in instead"</> if isSignup else <>"Sign up instead"</>}
                </button>
            </div>
            {error and <p style={{"color": "#d9534f", "margin": "0", "textAlign": "center"}}>{error}</p>}
        </div>
    </div>
}
