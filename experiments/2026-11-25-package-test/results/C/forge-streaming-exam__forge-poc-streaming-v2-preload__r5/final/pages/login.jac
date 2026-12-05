import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() { nav("/"); }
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

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h1 style={{"textAlign": "center"}}>📚 Study Helper</h1>
        <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <button onClick={lambda { signUp(); }} style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"display": "block", "width": "100%", "padding": "10px", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>Log in</button>
            {error and <p style={{"color": "red", "marginTop": "15px", "textAlign": "center"}}>{error}</p>}
        </div>
    </div>
}
