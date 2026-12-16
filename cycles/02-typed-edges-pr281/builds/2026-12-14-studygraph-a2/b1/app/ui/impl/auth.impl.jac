impl AuthScreen(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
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
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                error = "Signing up is turned off on this server."
                    if mode == "register"
                    else "Signing in is not available.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": username.strip(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen, given);
            busy = False;
            await onDone();
        } except Exception as ex {
            busy = False;
            error = error_text(ex);
        }
    }

    def choose(to: str) {
        mode = to;
        error = "";
    }

    return <div className="auth-page">
        <div className="auth-card">
            <div className="brand brand-large"><span
                    className="brand-mark"
                    aria-hidden="true"
                >◈</span> StudyGraph</div>
            <p
                className="auth-tagline"
            >Turn your lecture notes into a knowledge graph, quizzes that find your weak spots, and a tutor that only uses your notes.</p>
            <div className="seg" role="tablist">
                <button
                    role="tab"
                    className={"seg-btn" + (" active" if mode == "login" else "")}
                    onClick={lambda { choose("login"); }}
                >Log in</button>
                <button
                    role="tab"
                    className={"seg-btn" + (" active" if mode == "register" else "")}
                    onClick={lambda { choose("register"); }}
                >Sign up</button>
            </div>
            <form className="auth-form" onSubmit={submit}>
                <label className="field">
                    <span>{"Username or email" if mode == "login" else "Username"}</span>
                    <input
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                        placeholder="e.g. alex"
                    />
                </label>
                {<label className="field">
                    <span>Email <em className="muted">(optional)</em></span>
                    <input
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
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                        placeholder={"At least 8 characters" if mode == "register" else ""}
                    />
                </label>
                {<div className="form-error" role="alert">{error}</div> if error != "" else None}
                <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                    {<Spinner /> if busy else None}
                    {("Create account" if mode == "register" else "Log in")
                        if not busy
                        else (" Creating account…" if mode == "register" else " Logging in…")}
                </button>
            </form>
        </div>
    </div>;
}
