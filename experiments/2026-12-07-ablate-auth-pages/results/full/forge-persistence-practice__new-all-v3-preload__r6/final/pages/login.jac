import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        nav("/");
    }

    async def signUp {
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed. Password must be 8+ characters and not common.";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>📝 KeepNotes</h1>
        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { logIn(); } }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "opacity": "1" if not isLoading else "0.6"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "opacity": "1" if not isLoading else "0.6"}}>
                Log in
            </button>
        </div>
        {error and <p style={{"color": "#d32f2f", "textAlign": "center", "marginTop": "10px"}}>{error}</p>}
    </div>
}
