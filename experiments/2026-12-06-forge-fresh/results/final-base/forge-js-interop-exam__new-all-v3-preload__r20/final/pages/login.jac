import from "@jac/runtime" { jacSignup, jacLogin, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        signingUp: bool = False;

    styles = {
        "page": {"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#f5f5f5", "fontFamily": "system-ui, -apple-system, sans-serif"},
        "card": {"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 4px 12px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"},
        "heading": {"textAlign": "center", "fontSize": "2rem", "marginBottom": "2rem", "color": "#333"},
        "form": {"display": "flex", "flexDirection": "column", "gap": "1rem"},
        "input": {"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "fontFamily": "inherit"},
        "button": {"padding": "0.75rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "secondBtn": {"padding": "0.75rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold", "marginTop": "0.5rem"},
        "error": {"color": "#ff6b6b", "textAlign": "center", "marginTop": "0.5rem"},
        "buttonGroup": {"display": "flex", "gap": "1rem", "marginTop": "1rem"}
    };

    async def signup {
        error = "";
        if not username.strip() or not password.strip() {
            error = "Username and password required";
            return;
        }
        if len(password) < 8 {
            error = "Password must be at least 8 characters";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None {
            error = "Signup returned no result - server error";
            return;
        }
        if not res.success {
            error = "Username may already exist - try another";
            return;
        }
        error = "Signup successful! Logging in...";
        await login();
    }

    async def login {
        error = "";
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
    }

    <div style={styles["page"]}>
        <div style={styles["card"]}>
            <h1 style={styles["heading"]}>📔 My Journal</h1>
            <div style={styles["form"]}>
                <input
                    type="text"
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    style={styles["input"]}
                />
                <input
                    type="password"
                    placeholder="Password (8+ chars)"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    style={styles["input"]}
                />
                <div style={styles["buttonGroup"]}>
                    <button
                        onClick={lambda { login(); }}
                        style={styles["button"]}
                    >
                        Log in
                    </button>
                    <button
                        onClick={lambda { signup(); }}
                        style={styles["secondBtn"]}
                    >
                        Sign up
                    </button>
                </div>
            </div>
            {error and <p style={styles["error"]}>{error}</p>}
        </div>
    </div>
}
