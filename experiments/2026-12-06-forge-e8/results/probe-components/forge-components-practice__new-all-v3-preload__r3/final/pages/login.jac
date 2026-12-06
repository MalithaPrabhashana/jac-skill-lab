import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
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

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        isLoading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    outerStyle: dict[str, str] = {"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#f5f5f5"};
    containerStyle: dict[str, str] = {"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"};
    h1Style: dict[str, str] = {"textAlign": "center", "marginBottom": "1.5rem", "color": "#2c3e50"};
    inputWrapperStyle: dict[str, str] = {"marginBottom": "1rem"};
    inputStyle: dict[str, str] = {"width": "100%", "padding": "0.75rem", "fontSize": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"};
    errorStyle: dict[str, str] = {"color": "#e74c3c", "marginBottom": "1rem", "textAlign": "center"};
    buttonContainerStyle: dict[str, str] = {"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"};
    signupBtnStyle: dict[str, str] = {"flex": "1", "padding": "0.75rem", "fontSize": "1rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};
    loginBtnStyle: dict[str, str] = {"flex": "1", "padding": "0.75rem", "fontSize": "1rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};

    <div style={outerStyle}>
        <div style={containerStyle}>
            <h1 style={h1Style}>Game Night Scoreboard</h1>

            <div style={inputWrapperStyle}>
                <input placeholder="Username" value={username} disabled={isLoading}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                    style={inputStyle}/>
            </div>

            <div style={inputWrapperStyle}>
                <input placeholder="Password" type="password" value={password} disabled={isLoading}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                    style={inputStyle}/>
            </div>

            {error and <p style={errorStyle}>{error}</p>}

            <div style={buttonContainerStyle}>
                <button onClick={lambda { signUp(); }} disabled={isLoading}
                    style={signupBtnStyle}>Sign up</button>
                <button onClick={lambda { logIn(); }} disabled={isLoading}
                    style={loginBtnStyle}>Log in</button>
            </div>
        </div>
    </div>
}
