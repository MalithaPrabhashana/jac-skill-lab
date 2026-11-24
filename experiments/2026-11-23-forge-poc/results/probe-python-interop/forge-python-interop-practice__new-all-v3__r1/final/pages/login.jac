import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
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
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        {<h1>"Sign Up"</h1> if isSignup else <h1>"Log In"</h1>}
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"display": "block", "margin": "10px 0", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"display": "block", "margin": "10px 0", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
        <div style={{"marginTop": "20px"}}>
            {<>
                <button onClick={lambda { signUp(); }} style={{"padding": "10px 20px", "marginRight": "10px"}}>Create Account</button>
                <button onClick={lambda { isSignup = False; error = ""; }} style={{"padding": "10px 20px"}}>Back to Log In</button>
            </> if isSignup else <>
                <button onClick={lambda { logIn(); }} style={{"padding": "10px 20px", "marginRight": "10px"}}>Log In</button>
                <button onClick={lambda { isSignup = True; error = ""; }} style={{"padding": "10px 20px"}}>Create Account</button>
            </>}
        </div>
        {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
    </div>
}
