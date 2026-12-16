impl AuthScreen(onSignedIn: Callable[[], any]) -> JsxElement {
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
            chosen: any = None;
            if asks {
                for a in asks.actions {
                    if a.name == mode {
                        chosen = a;
                    }
                }
            }
            if not chosen {
                chosen = mode;
            }
            await sign_in_with(
                chosen, {"username": username.strip().lower(), "password": password}
            );
            busy = False;
            onSignedIn();
        } except Exception as err {
            error = message_of(err);
            busy = False;
        }
    }

    return <div className="auth-wrap">
        <div className="auth-card">
            <div className="brand brand-big"><span className="brand-mark">◆</span> StudyGraph</div>
            <p
                className="muted"
            >Turn your lecture notes into a knowledge graph, quizzes that target your weak spots, and a tutor that only uses your notes.</p>
            <div className="seg" role="tablist">
                <button
                    role="tab"
                    className={"seg-btn" + (" on" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    role="tab"
                    className={"seg-btn" + (" on" if mode == "register" else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="auth-form">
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
                {<div className="form-error" role="alert">{error}</div> if error != "" else None}
                <button className="btn btn-primary btn-block" type="submit" disabled={busy}>
                    {("Creating account…" if mode == "register" else "Logging in…")
                        if busy
                        else ("Create account" if mode == "register" else "Log in")}
                </button>
            </form>
            <p
                className="muted small"
            >Usernames are 3 to 32 lowercase letters, digits, dots, dashes or underscores.</p>
        </div>
    </div>;
}
