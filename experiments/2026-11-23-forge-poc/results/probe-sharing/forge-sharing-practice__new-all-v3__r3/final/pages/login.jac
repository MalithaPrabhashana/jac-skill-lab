import from "@jac/runtime" { jacSignup, jacLogin, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    async def handleSignUp {
        if len(username.strip()) < 3 {
            error = "Username must be at least 3 characters";
            return;
        }
        isSigningUp = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isSigningUp = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/");
        } else {
            error = "Login failed after signup";
        }
    }

    async def handleLogIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/");
        } else {
            error = "Invalid username or password";
        }
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>Documents App</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                style={{"width": "100%", "padding": "8px", "fontSize": "16px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                style={{"width": "100%", "padding": "8px", "fontSize": "16px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { handleLogIn(); }}
                style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                Log in
            </button>
            <button onClick={lambda { handleSignUp(); }}
                style={{"flex": "1", "padding": "10px", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px"}}>
                Sign up
            </button>
        </div>
    </div>
}
