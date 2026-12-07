import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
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

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "background": "#f5f5f5"}}>
        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"marginTop": "0", "textAlign": "center", "color": "#2c3e50"}}>📋 Feedback Log</h1>
            <p style={{"textAlign": "center", "color": "#7f8c8d"}}>Manage customer feedback for your bakery supply shop</p>

            <div style={{"margin": "1.5rem 0"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Username</label>
                <input
                    type="text"
                    placeholder="Enter username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}
                />
            </div>

            <div style={{"margin": "1.5rem 0"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Password</label>
                <input
                    type="password"
                    placeholder="8+ characters"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem"}}
                />
            </div>

            {error and <p style={{"color": "#e74c3c", "margin": "1rem 0", "padding": "0.75rem", "background": "#fadbd8", "borderRadius": "4px"}}>{error}</p>}

            <div style={{"display": "flex", "gap": "0.5rem", "margin": "2rem 0"}}>
                <button
                    onClick={lambda { signUp(); }}
                    style={{"flex": "1", "padding": "0.75rem", "background": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Sign up
                </button>
                <button
                    onClick={lambda { logIn(); }}
                    style={{"flex": "1", "padding": "0.75rem", "background": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Log in
                </button>
            </div>

            <p style={{"fontSize": "0.875rem", "color": "#7f8c8d", "textAlign": "center", "marginTop": "1.5rem"}}>
                Password must be 8+ characters and not common.
            </p>
        </div>
    </div>
}
