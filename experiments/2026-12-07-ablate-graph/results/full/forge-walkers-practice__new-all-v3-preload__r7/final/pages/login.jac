import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has isSignUp: bool = False;

    nav = useNavigate();

    async def signUp {
        if len(username) < 3 {
            error = "Username must be at least 3 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed - username may be taken or password too weak (8+ chars, not common)";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Sign up succeeded but login failed";
            return;
        }
        nav("/");
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed - check username and password";
            return;
        }
        nav("/");
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>Trip Planner</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "#ff6b6b", "marginBottom": "15px", "fontSize": "14px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>Log in</button>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>Sign up</button>
        </div>
    </div>
}
