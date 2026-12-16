impl AuthForm(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        name = username.strip().lower();
        if name == "" or password == "" {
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
            chosen = [a for a in asks.actions if a.name == mode];
            if len(chosen) == 0 {
                error = "Signing in is not available right now.";
            } else {
                given: dict[str, str] = {"username": name, "password": password};
                if mode == "register" and email.strip() != "" {
                    given["email"] = email.strip();
                }
                await sign_in_with(chosen[0], given);
                await onDone();
            }
        } except RemoteError as err {
            error = err.detail;
        } except Exception as err {
            error = f"Could not reach StudyGraph: {err}";
        }
        busy = False;
    }

    return <div className="auth-screen">
        <section className="auth-hero">
            <div className="brand brand-large"><span
                    className="brand-mark"
                >◆</span> StudyGraph</div>
            <h1>Turn your lecture notes into a map you can master.</h1>
            <ul className="auth-points">
                <li><strong
                    >Upload</strong> PDFs, text, or photos of handwritten notes and whiteboards.</li>
                <li><strong>See</strong> the key concepts linked into a knowledge graph.</li>
                <li><strong>Quiz</strong> your weak spots with spaced repetition.</li>
                <li><strong>Ask</strong> a tutor that answers only from your own notes.</li>
            </ul>
        </section>
        <form className="auth-card card" onSubmit={submit}>
            <div className="segmented" role="tablist">
                <button
                    type="button"
                    role="tab"
                    className={"seg" + (" active" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    className={"seg" + (" active" if mode == "register" else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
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
                <span>Email <em className="muted">(optional)</em></span>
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
                    autoComplete={"new-password" if mode == "register" else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                    placeholder={"At least 8 characters" if mode == "register" else ""}
                />
            </label>
            <ErrorBox message={error} />
            <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                {<Spinner label="Please wait" />
                    if busy
                    else ("Log in" if mode == "login" else "Create account")}
            </button>
            <p className="muted small center">
                {"New here? " if mode == "login" else "Already have an account? "}
                <button
                    type="button"
                    className="link-btn"
                    onClick={lambda {
                        mode = "register" if mode == "login" else "login";
                        error = "";
                    }}
                >{"Create an account" if mode == "login" else "Log in"}</button>
            </p>
        </form>
    </div>;
}
