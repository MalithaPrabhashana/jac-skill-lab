impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    can with entry {
        saved = localStorage.getItem("sg-theme");
        is_dark = saved == "dark"
            or (saved != "light" and window.matchMedia("(prefers-color-scheme: dark)").matches);
        document.documentElement.setAttribute("data-theme", "dark" if is_dark else "light");
    }

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter your username and password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Choose a password of at least 8 characters.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                error = "This way of signing in is not available.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen, given);
            navigate("/");
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <div className="brand">
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </div>
            <p
                className="auth-tagline"
            >Turn your lecture notes into a knowledge graph, quizzes and a tutor.</p>
            <div className="auth-switch" role="tablist">
                <button
                    type="button"
                    className={"active" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"active" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form onSubmit={submit}>
                <label className="field">
                    <span>Username</span>
                    <input
                        className="input"
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                {<label className="field">
                    <span>Email (optional)</span>
                    <input
                        className="input"
                        type="email"
                        name="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </label>
                    if mode == "register"
                    else None}
                <label className="field">
                    <span>Password</span>
                    <input
                        className="input"
                        type="password"
                        name="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<div className="error-box" role="alert">
                    <span>⚠️</span>
                    <div className="msg">{error}</div>
                </div>
                    if error != ""
                    else None}
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                    style={{"width": "100%", "marginTop": "6px"}}
                >
                    {"Please wait…"
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
            {<p
                className="small faint"
                style={{"marginTop": "12px", "textAlign": "center"}}
            >Usernames are 3–32 lowercase letters, digits, dots, dashes or underscores.</p>
                if mode == "register"
                else None}
        </div>
    </div>;
}
