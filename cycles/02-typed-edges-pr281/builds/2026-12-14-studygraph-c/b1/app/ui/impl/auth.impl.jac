impl AuthScreen(on_done: any, theme: str, on_theme: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has email: str = "";
    has busy: bool = False;
    has error: str = "";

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
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                error = "Signing in is not available right now.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen, given);
            busy = False;
            await on_done();
        } except RemoteError as err {
            busy = False;
            error = err.detail or "Could not sign you in. Check your connection and try again.";
        }
    }

    return <div className="auth-page">
        <button
            className="icon-btn auth-theme"
            onClick={on_theme}
            aria-label="Toggle dark mode"
            title="Toggle dark mode"
        >{"☀" if theme == "dark" else "☾"}</button>
        <div className="auth-hero">
            <div className="brand brand-lg"><span className="brand-mark">◆</span> StudyGraph</div>
            <h1>Turn your lecture notes into a map you can master.</h1>
            <p
            >Upload notes, PDFs or photos of the whiteboard. StudyGraph pulls out the key concepts, links them into a knowledge graph, quizzes you on your weak spots and answers questions from your own notes.</p>
            <ul className="auth-points">
                <li><span>⬆</span> Upload PDFs, text and photos</li>
                <li><span>◎</span> See every concept as an interactive map</li>
                <li><span>✓</span> Spaced-repetition quizzes, weakest first</li>
                <li><span>✦</span> A tutor that cites your notes</li>
            </ul>
        </div>
        <form className="auth-card card" onSubmit={submit}>
            <div className="seg">
                <button
                    type="button"
                    className={"seg-btn" + (" active" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"seg-btn" + (" active" if mode == "register" else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <h2>{"Welcome back" if mode == "login" else "Create your account"}</h2>
            <label className="field">
                <span>Username</span>
                <input
                    name="username"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                    placeholder="e.g. alex"
                />
            </label>
            {<label className="field">
                <span>Email <em>(optional)</em></span>
                <input
                    name="email"
                    type="email"
                    autoComplete="email"
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                    placeholder="you@school.edu"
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
                    placeholder={"Your password" if mode == "login" else "At least 8 characters"}
                />
            </label>
            {<p className="form-error" role="alert">{error}</p> if error != "" else None}
            <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                {("Please wait…" if busy else ("Log in" if mode == "login" else "Create account"))}
            </button>
            <p className="muted small center">
                {"New here? " if mode == "login" else "Already have an account? "}
                <a
                    href="#"
                    onClick={lambda (e: any) {
                        e.preventDefault();
                        mode = "register" if mode == "login" else "login";
                        error = "";
                    }}
                >{"Create an account" if mode == "login" else "Log in"}</a>
            </p>
        </form>
    </div>;
}
