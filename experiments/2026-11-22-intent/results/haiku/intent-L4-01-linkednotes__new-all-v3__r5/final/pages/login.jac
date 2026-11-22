import from "@jac/runtime" { jacSignup, jacLogin, SignupResult, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    nav = useNavigate();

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

    <div style={dict[str, str]({"maxWidth": "400px", "margin": "100px auto", "padding": "20px"})}>
        <h1 style={dict[str, str]({"textAlign": "center"})}>📝 LinkedNotes</h1>
        <div style={dict[str, str]({"display": "flex", "flexDirection": "column", "gap": "15px"})}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "16px"})}/>
            <input placeholder="Password (8+ characters)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "16px"})}/>
            {error and <p style={dict[str, str]({"color": "red", "textAlign": "center"})}>{error}</p>}
            <button onClick={lambda { signUp(); }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "none", "background": "#4CAF50", "color": "white", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"})}>
                Sign up
            </button>
            <button onClick={lambda { logIn(); }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "none", "background": "#2196F3", "color": "white", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"})}>
                Log in
            </button>
        </div>
    </div>
}
