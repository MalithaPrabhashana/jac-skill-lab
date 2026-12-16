impl AuthScreen(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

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
            asks = await sign_in_asks();
            if asks is None {
                await onDone();
                return;
            }
            chosen = [a for a in asks.actions if a.name == mode];
            if len(chosen) == 0 {
                error = "This way of signing in is not available.";
                busy = False;
                return;
            }
            given = {"username": username.strip(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen[0], given);
            busy = False;
            await onDone();
        } except RemoteError as err {
            busy = False;
            error = error_text(err);
        }
    }

    def switch_to(next_mode: str) {
        mode = next_mode;
        error = "";
    }

    return <div className="auth-wrap">
        <div className="auth-card">
            <div className="brand brand-large"><span
                    className="brand-mark"
                >◆</span> StudyGraph</div>
            <p
                className="muted auth-tag"
            >Turn your lecture notes into a knowledge graph, quizzes that target your weak spots, and a tutor that only answers from your notes.</p>
            <div className="seg" role="tablist">
                <button
                    type="button"
                    className={"seg-btn" + (" on" if mode == "login" else "")}
                    onClick={lambda { switch_to("login"); }}
                >Log in</button>
                <button
                    type="button"
                    className={"seg-btn" + (" on" if mode == "register" else "")}
                    onClick={lambda { switch_to("register"); }}
                >Sign up</button>
            </div>
            <form className="auth-form" onSubmit={submit}>
                <label className="field">
                    <span>{"Username or email" if mode == "login" else "Username"}</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                {<label className="field">
                    <span>Email <em className="muted">(optional)</em></span>
                    <input
                        name="email"
                        type="email"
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
                        name="password"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<div className="form-error" role="alert">{error}</div> if error != "" else None}
                <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </div>;
}
