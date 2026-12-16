impl AuthScreen(onDone: Callable[[], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has confirm: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        name = username.strip().lower();
        if name == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and password != confirm {
            error = "The two passwords do not match.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            wanted = "register" if mode == "register" else "login";
            picked: any = None;
            for a in asks.actions {
                if a.name == wanted {
                    picked = a;
                }
            }
            if picked is None {
                error = "Signing in is not available right now.";
                busy = False;
                return;
            }
            await sign_in_with(picked, {"username": name, "password": password});
            busy = False;
            onDone();
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    def switch_to(next: str) {
        mode = next;
        error = "";
    }

    return <div className="auth-wrap">
        <div className="auth-hero">
            <div className="brand" style={{"color": "white", "padding": "0"}}><span
                    className="logo"
                    style={{"background": "rgba(255,255,255,0.2)"}}
                >◈</span> StudyGraph
            </div>
            <h1>Turn your lecture notes into a map you can master.</h1>
            <ul>
                <li>Upload PDFs, text, or photos of handwritten notes and whiteboards.</li>
                <li>See every key concept linked in an interactive knowledge graph.</li>
                <li>Quiz your weak spots with spaced repetition.</li>
                <li>Ask a tutor that answers only from your own notes.</li>
            </ul>
        </div>
        <div className="auth-panel">
            <form className="auth-card card" onSubmit={submit}>
                <h2>{"Welcome back" if mode == "login" else "Create your account"}</h2>
                <p className="muted small">
                    {"Sign in to continue studying."
                        if mode == "login"
                        else "It takes ten seconds. Your notes stay private to you."}
                </p>
                <div className="auth-switch">
                    <button
                        type="button"
                        className={"on" if mode == "login" else ""}
                        onClick={lambda { switch_to("login"); }}
                    >Log in</button>
                    <button
                        type="button"
                        className={"on" if mode == "register" else ""}
                        onClick={lambda { switch_to("register"); }}
                    >Sign up</button>
                </div>
                <label className="field">Username
                    <input
                        className="input"
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label className="field">Password
                    <input
                        className="input"
                        name="password"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<label className="field">Confirm password
                    <input
                        className="input"
                        name="confirm"
                        type="password"
                        autoComplete="new-password"
                        value={confirm}
                        onInput={lambda (e: any) { confirm = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                {<div className="error-box"><div className="msg">{error}</div></div>
                    if error != ""
                    else None}
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                    style={{"width": "100%", "marginTop": "0.4rem"}}
                >
                    {"Please wait…"
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </div>;
}
