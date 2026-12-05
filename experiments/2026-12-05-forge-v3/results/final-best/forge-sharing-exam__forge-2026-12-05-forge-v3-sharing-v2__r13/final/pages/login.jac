import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
        username = "";
        password = "";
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
        <h1>Recipe Box</h1>
        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log in
            </button>
        </div>
        {error and <p style={{"color": "#ff6b6b", "marginTop": "10px"}}>{error}</p>}
    </div>
}
