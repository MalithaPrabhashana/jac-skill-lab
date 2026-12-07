import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub Login -> JsxPage {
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "textAlign": "center", "fontFamily": "sans-serif"}}>
        <h1>Briefly</h1>
        <p style={{"color": "#666"}}>Summarize your emails, articles, and notes</p>

        <div style={{"background": "#f5f5f5", "padding": "20px", "borderRadius": "8px"}}>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px"}}/>
            </div>

            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px"}}/>
            </div>

            <div style={{"marginBottom": "15px"}}>
                <button onClick={lambda { signUp(); }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "background": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}>Sign up</button>
                <button onClick={lambda { logIn(); }} style={{"width": "100%", "padding": "10px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}>Log in</button>
            </div>

            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
        </div>
    </div>
}
