import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def try_login {
        error = "";
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/");
    }

    async def try_signup {
        error = "";
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed after sign up";
            return;
        }
        nav("/");
    }

    return <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px", "fontFamily": "system-ui, sans-serif"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>📔 My Journal</h1>
        <div style={{"marginBottom": "1rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Username</label>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "1.5rem"}}>
            <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Password</label>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}
        <button onClick={lambda { try_signup(); }}
            style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
            Sign up
        </button>
        <button onClick={lambda { try_login(); }}
            style={{"width": "100%", "padding": "0.5rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
            Log in
        </button>
    </div>;
}
