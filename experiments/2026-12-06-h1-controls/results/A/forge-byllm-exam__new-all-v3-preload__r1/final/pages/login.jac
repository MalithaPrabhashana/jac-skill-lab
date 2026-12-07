import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignup: bool = False;

    nav = useNavigate();

    async def handleLogin {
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
        nav("/");
    }

    async def handleSignup {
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
        await handleLogin();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"marginTop": "0"}}>Feedback Analyzer</h1>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Username</label>
            <input type="text" placeholder="Enter username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Password</label>
            <input type="password" placeholder="Enter password (8+ chars)" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda {
                isSignup = True;
                handleSignup();
            }} style={{"flex": "1", "padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                Sign Up
            </button>
            <button onClick={lambda { handleLogin(); }} style={{"flex": "1", "padding": "10px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                Log In
            </button>
        </div>
    </div>
}
