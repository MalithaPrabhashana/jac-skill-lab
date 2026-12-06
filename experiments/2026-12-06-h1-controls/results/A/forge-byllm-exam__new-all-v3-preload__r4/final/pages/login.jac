import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, SignupResult }
import from "@jac/runtime" { useNavigate }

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "textAlign": "center"}}>
        <h1>Feedback Analyzer</h1>
        <p style={{"color": "#666", "marginBottom": "30px"}}>Analyze customer feedback in seconds</p>

        <div style={{"backgroundColor": "#f9f9f9", "padding": "30px", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "15px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "20px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}
            />
            {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}

            <button
                onClick={lambda { signUp(); }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
            >
                Sign up
            </button>
            <button
                onClick={lambda { logIn(); }}
                style={{"width": "100%", "padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
            >
                Log in
            </button>
        </div>
    </div>
}
