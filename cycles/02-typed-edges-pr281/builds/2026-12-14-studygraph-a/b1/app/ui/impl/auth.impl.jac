impl AuthScreen(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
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
            chosen: any = None;
            for a in asks.actions {
                if a.name == wanted {
                    chosen = a;
                }
            }
            if chosen is None {
                error = "Signing in is not available right now.";
                busy = False;
                return;
            }
            await sign_in_with(
                chosen, {"username": username.strip().lower(), "password": password}
            );
            busy = False;
            await onDone();
        } except RemoteError as err {
            busy = False;
            error = err.detail or "Could not reach StudyGraph. Try again.";
        }
    }

    return <div className="auth-wrap">
        <div className="auth-card">
            <div className="brand brand-large">
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </div>
            <p
                className="auth-tag"
            >Turn your lecture notes into a knowledge graph, quizzes that find your weak spots, and a tutor that only uses your notes.</p>
            <div className="seg">
                <button
                    className={"seg-btn" + (" on" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    className={"seg-btn" + (" on" if mode == "register" else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form className="auth-form" onSubmit={submit}>
                <label className="field">
                    <span>Username</span>
                    <input
                        value={username}
                        autoComplete="username"
                        placeholder="e.g. alex"
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Password</span>
                    <input
                        type="password"
                        value={password}
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        placeholder={"At least 8 characters" if mode == "register" else ""}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<div className="form-error" role="alert">{error}</div> if error != "" else None}
                <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                    {("Creating account..." if mode == "register" else "Logging in...")
                        if busy
                        else ("Create account" if mode == "register" else "Log in")}
                </button>
            </form>
            <p
                className="auth-hint"
            >Usernames are 3 to 32 lowercase letters, digits, dots, dashes or underscores.</p>
        </div>
    </div>;
}
