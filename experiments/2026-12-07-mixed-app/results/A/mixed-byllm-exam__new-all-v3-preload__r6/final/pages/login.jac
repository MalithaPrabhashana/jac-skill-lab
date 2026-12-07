import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "30px", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>Team Inbox</h1>
        <div style={{"marginBottom": "15px"}}>
            <input
                placeholder="Username"
                value={username}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "16px", "boxSizing": "border-box"}}
            />
        </div>
        <div style={{"marginBottom": "20px"}}>
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                disabled={loading}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "16px", "boxSizing": "border-box"}}
            />
        </div>
        {error and <p style={{"color": "#cc0000", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button
                onClick={lambda { signUp(); }}
                disabled={loading}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}
            >
                {loading and "Loading..."} {not loading and "Sign Up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={loading}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}
            >
                {loading and "Loading..."} {not loading and "Log In"}
            </button>
        </div>
    </div>
}
