import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }
import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

    nav = useNavigate();

    async def doSignUp {
        if len(username.strip()) == 0 or len(password.strip()) == 0 {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await doLogin();
    }

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    <div style={{"maxWidth": "300px", "margin": "50px auto"}}>
        <h1>📔 Journal</h1>
        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            {error and <p style={{"color": "red", "fontSize": "14px"}}>{error}</p>}
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { isSignUp = not isSignUp; error = ""; }}
                style={{"flex": "1", "padding": "8px", "cursor": "pointer"}}>
                {"Have an account?" if isSignUp else "Need an account?"}
            </button>
            <button onClick={lambda { if isSignUp { doSignUp(); } else { doLogin(); } }}
                style={{"flex": "1", "padding": "8px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none"}}>
                {"Sign Up" if isSignUp else "Log In"}
            </button>
        </div>
    </div>
}
