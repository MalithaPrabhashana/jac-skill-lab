import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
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

    <div style={{"maxWidth": "400px", "margin": "4rem auto"}}>
        <h1>📄 SharedDocs</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#fafafa"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
            <div style={{"display": "flex", "gap": "1rem"}}>
                <button id="signup-btn" onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Sign up
                </button>
                <button id="login-btn" onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Log in
                </button>
            </div>
            {error and <p style={{"color": "#d32f2f", "textAlign": "center"}}>{error}</p>}
        </div>
    </div>
}
