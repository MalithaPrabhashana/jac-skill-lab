import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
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
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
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
        <h2>Journal Login</h2>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Username</label>
            <input type="text" placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                disabled={loading}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px"}}>Password</label>
            <input type="password" placeholder="Password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                disabled={loading}/>
        </div>
        {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}} disabled={loading}>
                {loading and "..." or "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px", "cursor": "pointer"}} disabled={loading}>
                {loading and "..." or "Log in"}
            </button>
        </div>
    </div>
}
