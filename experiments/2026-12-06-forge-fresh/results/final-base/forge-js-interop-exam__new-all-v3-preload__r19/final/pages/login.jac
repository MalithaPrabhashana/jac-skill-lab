import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        error = "";
    }

    async def signUp {
        loading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    container_style: dict[str, str] = {"display": "flex", "flexDirection": "column", "maxWidth": "300px", "margin": "50px auto"};
    title_style: dict[str, str] = {"textAlign": "center"};
    input_style: dict[str, str] = {"padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px"};
    input_last_style: dict[str, str] = {"padding": "10px", "marginBottom": "20px", "border": "1px solid #ccc", "borderRadius": "4px"};
    btn_signup_style: dict[str, str] = {"padding": "10px", "marginBottom": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"};
    btn_login_style: dict[str, str] = {"padding": "10px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"};
    error_style: dict[str, str] = {"color": "#d32f2f", "marginTop": "15px", "textAlign": "center"};

    <div style={container_style}>
        <h2 style={title_style}>Welcome to My Journal</h2>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            disabled={loading}
            style={input_style}/>
        <input placeholder="Password (8+ chars)" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            disabled={loading}
            style={input_last_style}/>
        <button onClick={lambda { signUp(); }} disabled={loading}
            style={btn_signup_style}>
            {<span>{"Loading..."}</span> if loading else <span>{"Sign up"}</span>}
        </button>
        <button onClick={lambda { logIn(); }} disabled={loading}
            style={btn_login_style}>
            {<span>{"Loading..."}</span> if loading else <span>{"Log in"}</span>}
        </button>
        {error and <p style={error_style}>{error}</p>}
    </div>
}
