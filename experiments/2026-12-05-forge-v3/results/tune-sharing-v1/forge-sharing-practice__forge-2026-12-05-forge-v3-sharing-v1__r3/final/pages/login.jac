import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult, useNavigate }
import from store { ensure_profile, set_username }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile();
        nav("/");
    }

    async def signUp {
        if len(username.strip()) < 3 {
            error = "Username must be at least 3 characters";
            return;
        }

        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }

        success: bool = False;
        success = await jacLogin(username, password);
        if not success {
            error = "Login after signup failed";
            return;
        }

        saved: bool = False;
        saved = await set_username(username);
        if not saved {
            error = "Failed to save username";
            return;
        }

        await ensure_profile();
        nav("/");
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1>📄 Docs</h1>

        <div style={{"marginBottom": "20px"}}>
            <button onClick={lambda { isSignup = False; error = ""; }}
                    style={{"marginRight": "10px", "padding": "8px 16px", "fontWeight": not isSignup and "bold" or "normal"}}>
                Log In
            </button>
            <button onClick={lambda { isSignup = True; error = ""; }}
                    style={{"padding": "8px 16px", "fontWeight": isSignup and "bold" or "normal"}}>
                Sign Up
            </button>
        </div>

        <div style={{"border": "1px solid #ccc", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}}/>

            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}}/>

            <button onClick={lambda {
                            if isSignup { signUp(); } else { logIn(); }
                        }}
                    style={{"width": "100%", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
                {isSignup and "Sign Up" or "Log In"}
            </button>

            {error and <p style={{"color": "#cc0000", "marginTop": "10px"}}>{error}</p>}
        </div>

        <p style={{"marginTop": "20px", "fontSize": "14px", "color": "#666"}}>
            {isSignup
                and "Password must be 8+ characters. Your username helps others share docs with you."
                or "Welcome back! Log in with your credentials."}
        </p>
    </div>
}
