import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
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

    <div style={{ "display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "background": "#f5f5f5" }}>
        <div style={{ "background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 10px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "300px" }}>
            <h2 style={{ "textAlign": "center", "marginTop": "0" }}>📚 Study Stream</h2>
            <div style={{ "display": "flex", "flexDirection": "column", "gap": "1rem" }}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    disabled={loading}
                    style={{ "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem" }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    disabled={loading}
                    style={{ "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem" }}/>
                <button onClick={lambda { signUp(); }}
                    disabled={loading}
                    style={{ "background": "#4CAF50", "color": "white", "border": "none", "padding": "0.5rem", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem" }}>
                    {loading and "Loading..." or "Sign up"}
                </button>
                <button onClick={lambda { logIn(); }}
                    disabled={loading}
                    style={{ "background": "#2196F3", "color": "white", "border": "none", "padding": "0.5rem", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem" }}>
                    {loading and "Loading..." or "Log in"}
                </button>
                {error and <p style={{ "color": "red", "textAlign": "center" }}>{error}</p>}
            </div>
        </div>
    </div>
}
