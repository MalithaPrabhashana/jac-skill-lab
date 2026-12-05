import from "@jac/runtime" {
    jacSignup, jacLogin, SignupResult
}
import from store { ensure_profile }

def:pub Login -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignUp: bool = False;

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1>{"Create Account" if isSignUp else "Log In"}</h1>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "fontSize": "14px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "fontSize": "14px", "boxSizing": "border-box"}}/>
        </div>

        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}

        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button onClick={lambda {
                error = "";
                if isSignUp { signUp(); } else { logIn(); }
            }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>
                {"Sign up" if isSignUp else "Log in"}
            </button>
            <button onClick={lambda {
                isSignUp = not isSignUp;
                error = "";
            }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>
                {"Back to login" if isSignUp else "Create account"}
            </button>
        </div>
    </div>
}
