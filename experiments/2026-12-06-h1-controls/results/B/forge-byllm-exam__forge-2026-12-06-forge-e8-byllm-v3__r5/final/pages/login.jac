import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isLoading: bool = False;
    has signupText: str = "Sign up";
    has loginText: str = "Log in";

    async def logIn {
        isLoading = True;
        signupText = "Loading...";
        loginText = "Loading...";
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        signupText = "Sign up";
        loginText = "Log in";
        if not ok {
            error = "Login failed";
            return;
        }
    }

    async def signUp {
        isLoading = True;
        signupText = "Loading...";
        loginText = "Loading...";
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        signupText = "Sign up";
        loginText = "Log in";
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "system-ui, sans-serif"}}>
        <h1>Bakery Feedback Log</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px"}}/>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{"padding": "10px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{"padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                Log in
            </button>
            {error and <p style={{"color": "#f44336", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
