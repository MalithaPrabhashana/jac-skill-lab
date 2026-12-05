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
        if not ok {
            error = "Login failed";
            isLoading = False;
            return;
        }
        localStorage.setItem("username", username);
        nav("/");
    }

    async def signUp {
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        isLoading = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            isLoading = False;
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h1>📄 Shared Documents</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "fontSize": "16px", "boxSizing": "border-box"}}
                disabled={isLoading}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "fontSize": "16px", "boxSizing": "border-box"}}
                disabled={isLoading}/>
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }}
                style={{"flex": "1", "padding": "10px"}}
                disabled={isLoading}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "cursor": "pointer"}}
                disabled={isLoading}>
                Log in
            </button>
        </div>
        {error and <p style={{"color": "red", "marginTop": "15px"}}>{error}</p>}
    </div>
}
