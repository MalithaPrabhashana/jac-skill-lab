import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>📝 Text Summarizer</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "10px", "borderRadius": "4px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none"}}>Sign up</button>
            <button onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "10px", "borderRadius": "4px", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none"}}>Log in</button>
        </div>
    </div>
}
