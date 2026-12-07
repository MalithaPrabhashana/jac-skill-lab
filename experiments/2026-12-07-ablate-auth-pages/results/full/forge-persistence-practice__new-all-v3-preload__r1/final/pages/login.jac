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
        nav("/");
    }

    async def signUp {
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center"}}>📝 KeepNotes</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input
                placeholder="Username"
                value={username}
                disabled={isLoading}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "8px", "fontSize": "14px"}}
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                disabled={isLoading}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "8px", "fontSize": "14px"}}
            />
            <button onClick={lambda { signUp(); }} disabled={isLoading} style={{"padding": "8px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                {"Loading..." if isLoading else "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={isLoading} style={{"padding": "8px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                {"Loading..." if isLoading else "Log in"}
            </button>
            {error and <p style={{"color": "red", "textAlign": "center"}}>{error}</p>}
        </div>
    </div>
}
