import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "100px auto", "padding": "30px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "30px"}}>✈️ Trip Planner</h1>

        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        <div style={{"marginBottom": "20px"}}>
            <input placeholder="Password (8+ chars)" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
        </div>

        {error and <p style={{"color": "#d32f2f", "marginBottom": "15px", "textAlign": "center"}}>{error}</p>}

        <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": 1, "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": 1, "padding": "10px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Log in</button>
        </div>

        <p style={{"textAlign": "center", "fontSize": "14px", "color": "#666"}}>
            {<>"New here? "</>}
            <button onClick={lambda { error = ""; }} style={{"background": "none", "border": "none", "color": "#2196F3", "cursor": "pointer", "textDecoration": "underline"}}>
                {"Sign up"}
            </button>
        </p>
    </div>
}
