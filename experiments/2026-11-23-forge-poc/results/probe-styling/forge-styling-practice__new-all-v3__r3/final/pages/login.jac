import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    nav = useNavigate();

    async def perform_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed. Check your username and password.";
            return;
        }
        nav("/");
    }

    async def perform_signup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed. Username may be taken or password too weak (8+ chars, not common).";
            return;
        }
        await perform_login();
    }

    async def handle_submit {
        error = "";
        if not username.strip() or not password.strip() {
            error = "Please fill in both fields.";
            return;
        }
        if isSigningUp {
            await perform_signup();
        } else {
            await perform_login();
        }
    }

    btnText: str = "Sign Up" if isSigningUp else "Log In";
    toggleText: str = "Back to Login" if isSigningUp else "Create New Account";

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "background": "linear-gradient(135deg, #667eea 0%, #764ba2 100%)", "padding": "1rem"}}>
        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 10px 25px rgba(0,0,0,0.2)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "color": "#333", "marginBottom": "1.5rem"}}>📋 Task List</h1>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#666", "fontWeight": "500"}}>Username</label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}
                />
            </div>

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#666", "fontWeight": "500"}}>Password</label>
                <input
                    type="password"
                    placeholder="Minimum 8 characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}
                />
            </div>

            {error and <div style={{"background": "#fee", "border": "1px solid #fcc", "color": "#c33", "padding": "0.75rem", "borderRadius": "4px", "marginBottom": "1rem", "fontSize": "0.9rem"}}>
                {error}
            </div>}

            <button
                onClick={lambda { handle_submit(); }}
                style={{"width": "100%", "padding": "0.75rem", "background": "#667eea", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "bold", "cursor": "pointer", "marginBottom": "0.5rem"}}
            >
                {btnText}
            </button>

            <button
                onClick={lambda { isSigningUp = not isSigningUp; error = ""; }}
                style={{"width": "100%", "padding": "0.75rem", "background": "transparent", "color": "#667eea", "border": "1px solid #667eea", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "bold", "cursor": "pointer"}}
            >
                {toggleText}
            </button>
        </div>
    </div>
}
