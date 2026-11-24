import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isLoading: bool = False;

    async def logIn {
        isLoading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        isLoading = False;
        if not ok {
            error = "Login failed";
            return;
        }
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

    <div style={{"maxWidth": "400px", "margin": "4rem auto", "padding": "2rem", "border": "1px solid #ccc", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
        <h1 style={{"textAlign": "center"}}>StudyStream</h1>
        <p style={{"textAlign": "center", "color": "#666"}}>Learn at your own pace</p>

        <div>
            <div style={{"marginBottom": "1rem"}}>
                <input
                    placeholder="Username"
                    value={username}
                    disabled={isLoading}
                    onChange={lambda (e: any) { username = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <input
                    placeholder="Password (8+ chars)"
                    type="password"
                    value={password}
                    disabled={isLoading}
                    onChange={lambda (e: any) { password = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
            </div>

            {error and <p style={{"color": "#dc3545", "marginBottom": "1rem"}}>{error}</p>}

            <button
                type="button"
                disabled={isLoading}
                onClick={lambda { logIn(); }}
                style={{"width": "100%", "padding": "0.75rem", "marginBottom": "0.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
            >
                {<>Loading...</> if isLoading else <>Log in</>}
            </button>

            <button
                type="button"
                disabled={isLoading}
                onClick={lambda { signUp(); }}
                style={{"width": "100%", "padding": "0.75rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
            >
                {<>Loading...</> if isLoading else <>Sign up</>}
            </button>
        </div>
    </div>
}
