import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h2>{"Sign Up" if isSigningUp else "Log In"}</h2>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <button onClick={lambda { signUp(); }} style={{"padding": "10px", "fontSize": "16px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Sign Up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "10px", "fontSize": "16px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log In</button>
            {isSigningUp and <button onClick={lambda { isSigningUp = False; error = ""; }} style={{"padding": "10px", "fontSize": "16px", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Back to Login</button>}
        </div>
    </div>
}
