import from "@jac/runtime" {
    jacSignup,
    jacLogin,
    useNavigate,
    SignupResult,
    ChangeEvent
}

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def handle_login {
        if not username or not password {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def handle_signup {
        if not username or not password {
            error = "Please enter username and password";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed - username may already exist";
            isLoading = False;
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed after signup";
            return;
        }
        nav("/");
    }

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#ecf0f1"}}>
        <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "marginBottom": "1.5rem", "color": "#2c3e50"}}>
                📚 StudyStream
            </h1>
            <p style={{"textAlign": "center", "color": "#7f8c8d", "marginBottom": "2rem"}}>
                Learn with AI-powered answers
            </p>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#2c3e50", "fontWeight": "bold"}}>
                    Username
                </label>
                <input
                    type="text"
                    placeholder="Choose a username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#2c3e50", "fontWeight": "bold"}}>
                    Password
                </label>
                <input
                    type="password"
                    placeholder="Enter password (8+ chars)"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>

            {error and <div style={{"backgroundColor": "#fadbd8", "color": "#c0392b", "padding": "1rem", "borderRadius": "4px", "marginBottom": "1rem", "fontSize": "0.9rem"}}>
                {error}
            </div>}

            <div style={{"display": "flex", "gap": "1rem"}}>
                <button
                    onClick={lambda { handle_signup(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "bold", "cursor": "pointer"}}
                >
                    Sign up
                </button>
                <button
                    onClick={lambda { handle_login(); }}
                    style={{"flex": "1", "padding": "0.75rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "bold", "cursor": "pointer"}}
                >
                    Log in
                </button>
            </div>
        </div>
    </div>
}
