impl AuthScreen(onDone: any) -> JsxElement {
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
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            if asks is None {
                await onDone();
                return;
            }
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
            await sign_in_with(chosen, {"username": name, "password": password});
            busy = False;
            await onDone();
        } except RemoteError as err {
            busy = False;
            error = error_text(err);
        }
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <div className="brand"><div className="brand-mark">◆</div>StudyGraph</div>
            <div
                className="muted small"
            >Your AI study companion: notes in, knowledge graph out.</div>
            <div className="auth-tabs" role="tablist">
                <button
                    type="button"
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        className="input"
                        autoComplete="username"
                        value={username}
                        placeholder="e.g. alex_k"
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label className="field">Password
                    <input
                        className="input"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        placeholder="At least 8 characters"
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<label className="field">Confirm password
                    <input
                        className="input"
                        type="password"
                        autoComplete="new-password"
                        value={confirm}
                        onInput={lambda (e: any) { confirm = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                {<ErrorBox message={error} title="Could not continue" /> if error != "" else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {<span className="spinner" /> if busy else None}
                    {("Create account" if mode == "register" else "Log in")
                        if not busy
                        else "Please wait…"}
                </button>
            </form>
            <div className="features">
                <div>📄 Upload PDFs, text or photos of your notes</div>
                <div>🕸️ See your concepts as an interactive map</div>
                <div>🎯 Spaced-repetition quizzes on your weak spots</div>
                <div>💬 A tutor that answers only from your notes</div>
            </div>
        </div>
    </div>;
}
