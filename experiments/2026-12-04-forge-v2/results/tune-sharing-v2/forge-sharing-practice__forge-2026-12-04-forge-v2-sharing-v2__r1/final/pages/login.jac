import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }
import from store { ensure_user_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        loading = True;
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        await ensure_user_profile(username);
        nav("/");
    }

    async def signUp {
        loading = True;
        error = "";
        if len(username) < 3 {
            error = "Username must be at least 3 characters";
            loading = False;
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            loading = False;
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed. Username may already exist or password is too common.";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "30px", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>📄 Shared Documents</h1>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Username</label>
            <input placeholder="Enter username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "14px"}}/>
        </div>
        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Password</label>
            <input placeholder="Enter password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "14px"}}/>
        </div>
        {error and <p style={{"color": "#c00", "marginBottom": "15px", "padding": "10px", "background": "#fee", "borderRadius": "4px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} disabled={loading}
                style={{"flex": "1", "padding": "10px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": loading and "not-allowed" or "pointer", "opacity": loading and "0.6" or "1"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} disabled={loading}
                style={{"flex": "1", "padding": "10px", "background": "#00aa00", "color": "white", "border": "none", "borderRadius": "4px", "cursor": loading and "not-allowed" or "pointer", "opacity": loading and "0.6" or "1"}}>
                Log in
            </button>
        </div>
    </div>
}
