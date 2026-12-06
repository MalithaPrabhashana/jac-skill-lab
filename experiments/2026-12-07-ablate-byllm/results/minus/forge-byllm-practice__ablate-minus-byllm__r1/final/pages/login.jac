import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

    nav = useNavigate();

    if jacIsLoggedIn() { nav("/"); }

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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h2>Welcome to Briefly</h2>
        <p style={{"color": "#666"}}>Summarize text, track key points, gauge sentiment</p>

        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Username</label>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Password</label>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}

        <button onClick={lambda { signUp(); }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
            Sign up
        </button>
        <button onClick={lambda { logIn(); }} style={{"width": "100%", "padding": "10px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
            Log in
        </button>
    </div>
}
