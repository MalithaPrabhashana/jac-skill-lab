impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has email: str = "";
    has error: str = "";
    has busy: bool = False;

    async can with entry {
        apply_theme(current_theme());
        if await signed_in() {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Choose a password of at least 8 characters.";
            return;
        }
        busy = True;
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
            } else {
                given: dict[str, str] = {
                    "username": username.strip().lower(),
                    "password": password,
                };
                if mode == "register" and email.strip() != "" {
                    given["email"] = email.strip();
                }
                await sign_in_with(chosen, given);
                navigate("/");
            }
        } except Exception as err {
            error = error_text(err);
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="auth-card card">
            <div className="brand" style={{"padding": "0 0 0.75rem"}}>
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </div>
            <p
                className="muted"
            >Your AI study companion: turn lecture notes into a concept map, quizzes and a tutor that knows your notes.</p>
            <div className="auth-switch" role="tablist">
                <button
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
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
                        onInput={lambda (e: any) { username = e.target.value; }}
                        placeholder="e.g. alex_k"
                    /></label>
                {<label className="field">Email <span
                        className="muted small"
                    >(optional)</span><input
                        className="input"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                <label className="field">Password
                    <input
                        className="input"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                <ErrorBox message={error} />
                <button className="btn primary" type="submit" disabled={busy}>
                    {<span className="spinner" /> if busy else None}
                    {"Create account" if mode == "register" else "Log in"}
                </button>
                {<p
                    className="muted small"
                >Usernames are 3–32 lowercase letters, digits, dots, dashes or underscores.</p>
                    if mode == "register"
                    else None}
            </form>
        </div>
    </div>;
}
