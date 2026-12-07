import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    async def logIn {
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
        <h1>Trip Planner</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} disabled={isLoading}
                style={{"marginRight": "10px", "padding": "8px 15px", "cursor": "pointer"}}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading}
                style={{"padding": "8px 15px", "cursor": "pointer"}}>
                Log in
            </button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
