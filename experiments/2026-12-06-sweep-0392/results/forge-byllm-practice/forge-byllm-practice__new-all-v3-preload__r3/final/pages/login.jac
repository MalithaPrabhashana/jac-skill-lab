import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    nav = useNavigate();

    async def handleLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def handleSignup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await handleLogin();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1>Briefly</h1>
        <p style={{"color": "#666"}}>Summarize text, extract key points, and check sentiment</p>
        <div style={{"marginTop": "30px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { handleSignup(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer", "background": "#2196f3", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Sign up
                </button>
                <button onClick={lambda { handleLogin(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer", "background": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Log in
                </button>
            </div>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
