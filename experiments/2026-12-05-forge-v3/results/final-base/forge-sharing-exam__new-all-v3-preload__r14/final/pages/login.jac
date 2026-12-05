import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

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
        localStorage.setItem("username", username);
        nav("/");
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        # After signup, attempt to login immediately
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1 style={{"textAlign": "center"}}>📖 Recipe Box</h1>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "30px", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Username</label>
                <input
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "20px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Password</label>
                <input
                    placeholder="Enter password (8+ characters)"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                />
            </div>
            {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Sign Up</button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Log In</button>
            </div>
        </div>
    </div>
}
