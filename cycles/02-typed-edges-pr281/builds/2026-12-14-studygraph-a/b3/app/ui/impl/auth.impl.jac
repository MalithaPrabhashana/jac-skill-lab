impl AuthScreen(onSignedIn: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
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
            given: dict[str, str] = {"username": username.strip(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen, given);
            who = await signed_in_as();
            busy = False;
            onSignedIn(who);
        } except RemoteError as err {
            error = err.detail;
            busy = False;
        }
    }

    return <div className="auth">
        <div className="auth-art" aria-hidden="true">
            <div className="brand brand-big"><span className="brand-mark">◉</span> StudyGraph</div>
            <p
                className="auth-tagline"
            >Turn your lecture notes into a knowledge graph, then study the parts you are weakest at.</p>
            <ul className="auth-points">
                <li>Upload PDFs, text, or photos of handwritten notes</li>
                <li>See every concept and how they connect</li>
                <li>Spaced-repetition quizzes written from your notes</li>
                <li>A tutor that only answers from what you uploaded</li>
            </ul>
        </div>
        <form className="auth-card" onSubmit={submit}>
            <h1>{"Welcome back" if mode == "login" else "Create your account"}</h1>
            <div className="seg">
                <button
                    type="button"
                    className={"seg-btn" + (" on" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"seg-btn" + (" on" if mode == "register" else "")}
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
                    placeholder="e.g. alex_k"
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
                    placeholder="you@example.com"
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
                    placeholder="At least 8 characters"
                />
            </label>
            {<p className="form-error" role="alert">{error}</p> if error != "" else None}
            <button className="btn btn-primary btn-wide" type="submit" disabled={busy}>
                {("Logging in…" if mode == "login" else "Creating account…")
                    if busy
                    else ("Log in" if mode == "login" else "Create account")}
            </button>
        </form>
    </div>;
}
