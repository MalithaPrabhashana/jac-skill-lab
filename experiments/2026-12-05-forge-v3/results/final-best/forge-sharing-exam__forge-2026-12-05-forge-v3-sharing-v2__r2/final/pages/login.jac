import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, SignupResult }
import from store { ensure_profile }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSigningUp: bool = False;

    styles = {
        "container": {"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#fafaf8", "fontFamily": "system-ui, sans-serif"},
        "card": {"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0, 0, 0, 0.1)", "width": "100%", "maxWidth": "400px"},
        "title": {"fontSize": "2rem", "fontWeight": "bold", "marginBottom": "0.5rem", "textAlign": "center"},
        "subtitle": {"color": "#636e72", "textAlign": "center", "marginBottom": "2rem"},
        "input": {"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #dfe6e9", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"},
        "error": {"color": "#d63031", "marginBottom": "1rem", "textAlign": "center"},
        "buttonGroup": {"display": "flex", "gap": "0.5rem"},
        "buttonPrimary": {"flex": 1, "padding": "0.75rem", "backgroundColor": "#0984e3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "buttonSecondary": {"flex": 1, "padding": "0.75rem", "backgroundColor": "#b2bec3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"},
    };

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        await ensure_profile(username);
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await ensure_profile(username);
        await logIn();
    }

    <div style={styles["container"]}>
        <div style={styles["card"]}>
            <div style={styles["title"]}>🍳 Recipe Box</div>
            <div style={styles["subtitle"]}>Save and share your favorite recipes</div>

            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={styles["input"]}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) {
                    if e.key == "Enter" {
                        if isSigningUp { signUp(); } else { logIn(); }
                    }
                }}
                style={styles["input"]}/>

            {error and <p style={styles["error"]}>{error}</p>}

            <div style={styles["buttonGroup"]}>
                {isSigningUp and <>
                    <button onClick={lambda { signUp(); }} style={styles["buttonPrimary"]}>Create Account</button>
                    <button onClick={lambda { isSigningUp = False; error = ""; }} style={styles["buttonSecondary"]}>Back to Login</button>
                </>}
                {not isSigningUp and <>
                    <button onClick={lambda { logIn(); }} style={styles["buttonPrimary"]}>Log in</button>
                    <button onClick={lambda { isSigningUp = True; error = ""; }} style={styles["buttonSecondary"]}>Sign up</button>
                </>}
            </div>
        </div>
    </div>
}
