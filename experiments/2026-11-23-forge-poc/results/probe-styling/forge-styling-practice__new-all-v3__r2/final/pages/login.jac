import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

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

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#f5f5f5", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>Task List</h1>

            <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}/>

                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}/>

                <button onClick={lambda { isSigningUp = True; signUp(); }} style={{"padding": "0.75rem", "backgroundColor": "#1976d2", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}>
                    Sign up
                </button>

                <button onClick={lambda { isSigningUp = False; logIn(); }} style={{"padding": "0.75rem", "backgroundColor": "#388e3c", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}>
                    Log in
                </button>

                {<p style={{"color": "#d32f2f", "textAlign": "center"}}>{error}</p> if error else <></>}
            </div>
        </div>
    </div>
}
