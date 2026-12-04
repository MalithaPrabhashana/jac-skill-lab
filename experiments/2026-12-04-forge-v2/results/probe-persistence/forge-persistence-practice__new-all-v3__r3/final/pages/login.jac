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

    <div style={{"maxWidth": "400px", "margin": "2rem auto", "padding": "2rem", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "2rem"}}>Keep Notes</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                disabled={isLoading}
                style={{"padding": "0.75rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1rem"}}
            />
            <input
                placeholder="Password (8+ characters)"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                disabled={isLoading}
                style={{"padding": "0.75rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1rem"}}
            />
            {error and <p style={{"color": "red", "margin": "0.5rem 0"}}>{error}</p>}
            <button
                onClick={lambda { signUp(); }}
                disabled={isLoading}
                style={{"padding": "0.75rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}
            >
                {isLoading and "Loading..."}
                {not isLoading and "Sign up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={isLoading}
                style={{"padding": "0.75rem", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}
            >
                {isLoading and "Loading..."}
                {not isLoading and "Log in"}
            </button>
        </div>
    </div>
}
