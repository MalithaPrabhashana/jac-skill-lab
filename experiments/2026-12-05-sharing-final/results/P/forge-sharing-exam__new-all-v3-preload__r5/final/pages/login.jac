import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        mode: str = "login";

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed - check credentials";
            return;
        }
        nav("/");
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed - username may already exist";
            return;
        }
        await logIn();
    }

    async def toggleMode {
        if mode == "login" { mode = "signup"; } else { mode = "login"; }
        error = "";
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "30px", "border": "1px solid #ddd", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>
            {mode == "login" and "Log In" or "Sign Up"}
        </h1>

        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px"}}
        />

        <input
            placeholder="Password"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "10px", "marginBottom": "20px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px"}}
        />

        {error and <p style={{"color": "#ff6b6b", "marginBottom": "15px", "fontSize": "14px"}}>{error}</p>}

        <button
            onClick={lambda { if mode == "login" { logIn(); } else { signUp(); } }}
            style={{"width": "100%", "padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "marginBottom": "10px"}}
        >
            {mode == "login" and "Log In" or "Sign Up"}
        </button>

        <button
            onClick={lambda { toggleMode(); }}
            style={{"width": "100%", "padding": "10px", "background": "transparent", "color": "#0066cc", "border": "1px solid #0066cc", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
        >
            {mode == "login" and "Need an account? Sign up" or "Have an account? Log in"}
        </button>
    </div>
}
