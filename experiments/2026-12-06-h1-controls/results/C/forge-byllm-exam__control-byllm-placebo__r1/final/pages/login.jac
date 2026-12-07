import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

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

    <div style={{"maxWidth": "400px"}}>
        <h1>Feedback Log</h1>
        <p>Analyze and track customer feedback</p>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontSize": "14px"}}>Username</label>
            <input
                placeholder="Choose a username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontSize": "14px"}}>Password (8+ characters)</label>
            <input
                placeholder="Choose a password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}
        <button
            onClick={lambda { signUp(); }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
        >
            Sign up
        </button>
        <button
            onClick={lambda { logIn(); }}
            style={{"width": "100%", "padding": "10px", "background": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
        >
            Log in
        </button>
    </div>
}
