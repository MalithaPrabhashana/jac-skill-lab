import from "@jac/runtime" { jacSignup, jacLogin, jacIsLoggedIn, useNavigate, SignupResult }

glob screenStyle: dict[str, object] = {
    "minHeight": "100vh", "display": "flex", "alignItems": "center",
    "justifyContent": "center", "background": "#f9fafb",
    "fontFamily": "system-ui, -apple-system, sans-serif"
};
glob cardStyle: dict[str, object] = {
    "background": "#fff", "padding": "32px", "borderRadius": "12px",
    "boxShadow": "0 1px 4px rgba(0,0,0,0.08)", "width": "320px"
};
glob inputStyle: dict[str, object] = {
    "display": "block", "width": "100%", "padding": "10px",
    "marginBottom": "12px", "border": "1px solid #d1d5db",
    "borderRadius": "6px", "boxSizing": "border-box"
};
glob primaryBtnStyle: dict[str, object] = {
    "width": "100%", "padding": "10px", "background": "#2563eb",
    "color": "#fff", "border": "none", "borderRadius": "6px",
    "cursor": "pointer", "marginBottom": "8px"
};
glob secondaryBtnStyle: dict[str, object] = {
    "width": "100%", "padding": "10px", "background": "#fff",
    "color": "#2563eb", "border": "1px solid #2563eb", "borderRadius": "6px",
    "cursor": "pointer"
};
glob errorStyle: dict[str, object] = {"color": "#dc2626", "fontSize": "14px"};

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        busy: bool = False;

    nav = useNavigate();

    can with entry {
        if jacIsLoggedIn() {
            nav("/");
        }
    }

    async def logIn {
        busy = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        busy = False;
        if not ok {
            error = "Incorrect username or password.";
            return;
        }
        error = "";
        nav("/");
    }

    async def signUp {
        busy = True;
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            busy = False;
            error = "Could not sign up. Try a different username, or a password with 8+ characters.";
            return;
        }
        await logIn();
    }

    <div style={screenStyle}>
        <div style={cardStyle}>
            <h1 style={ {"marginTop": "0", "fontSize": "22px"} }>LinkedNotes</h1>
            <p style={ {"color": "#6b7280", "marginTop": "0"} }>Sign up or log in to your notes.</p>
            <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); logIn(); }}>
                <input
                    style={inputStyle}
                    placeholder="Username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input
                    style={inputStyle}
                    placeholder="Password"
                    type="password"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                {error and <p style={errorStyle}>{error}</p>}
                <button style={primaryBtnStyle} type="submit" disabled={busy}>Log in</button>
                <button style={secondaryBtnStyle} type="button" disabled={busy} onClick={lambda { signUp(); }}>Sign up</button>
            </form>
        </div>
    </div>
}
