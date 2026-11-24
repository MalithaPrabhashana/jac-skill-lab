import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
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
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1>Study Helper</h1>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Username</label>
            <input placeholder="Enter username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={loading}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Password</label>
            <input placeholder="Enter password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={loading}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} disabled={loading} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={loading} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>Log in</button>
        </div>
    </div>
}
