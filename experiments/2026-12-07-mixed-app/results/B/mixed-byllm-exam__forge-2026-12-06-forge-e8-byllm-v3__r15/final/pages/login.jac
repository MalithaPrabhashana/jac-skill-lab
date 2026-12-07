import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "react-router-dom" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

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
        <h1>{"Sign Up" if isSignUp else "Log In"}</h1>
        <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />
        <input
            type="password"
            placeholder="Password (8+ chars)"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
        />
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            {<>
                <button onClick={lambda { if isSignUp { signUp(); } else { logIn(); } }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>{"Create Account" if isSignUp else "Log In"}</button>
                <button onClick={lambda { isSignUp = not isSignUp; error = ""; }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>{"Back to Login" if isSignUp else "Sign Up"}</button>
            </> if username and password else <p style={{"color": "#999", "fontSize": "14px"}}>Enter username and password</p>}
        </div>
    </div>
}
