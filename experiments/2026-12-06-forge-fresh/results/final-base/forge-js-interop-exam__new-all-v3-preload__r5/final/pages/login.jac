import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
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
            error = "Username and password required";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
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

    <div style={{"maxWidth": "300px", "margin": "50px auto", "padding": "20px"}}>
        <h1>Journal</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; error = ""; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; error = ""; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "15px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} disabled={isLoading} style={{"flex": "1", "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} disabled={isLoading} style={{"flex": "1", "padding": "10px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red", "marginTop": "15px", "fontSize": "14px"}}>{error}</p>}
    </div>
}
