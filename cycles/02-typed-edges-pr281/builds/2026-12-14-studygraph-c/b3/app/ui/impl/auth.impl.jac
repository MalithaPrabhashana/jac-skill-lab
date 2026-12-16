impl AuthScreen(on_signed_in: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has email: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        name = username.strip().lower();
        if name == "" or password == "" {
            error = "Enter a username and a password.";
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
            if asks is None {
                who_now = await signed_in_as();
                on_signed_in(who_now);
                return;
            }
            picked: any = None;
            for a in asks.actions {
                if a.name == mode {
                    picked = a;
                }
            }
            if picked is None {
                error = "Signing up is not available on this server.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": name, "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(picked, given);
            who = await signed_in_as();
            on_signed_in(who);
        } except RemoteError as err {
            error = str(err.detail);
            busy = False;
        }
    }

    return <div className="auth-wrap">
        <div className="card auth-card stack">
            <div className="brand"><div className="brand-mark">◆</div>StudyGraph</div>
            <p className="muted" style={{"margin": "0"}}>
                Upload your lecture notes. Get a concept map, quizzes on your weak spots, and a tutor that only uses your notes.
            </p>
            <div className="tabs-inline">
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
                <label className="stack" style={{"gap": "4px"}}>
                    <span className="small muted">Username</span>
                    <input
                        className="input"
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                {<label className="stack" style={{"gap": "4px"}}>
                    <span className="small muted">Email (optional)</span>
                    <input
                        className="input"
                        name="email"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </label>
                    if mode == "register"
                    else None}
                <label className="stack" style={{"gap": "4px"}}>
                    <span className="small muted">Password</span>
                    <input
                        className="input"
                        name="password"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<div className="error-box"><span className="msg">{error}</span></div>
                    if error != ""
                    else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {(
                        "Please wait..."
                            if busy
                            else ("Log in" if mode == "login" else "Create account")
                    )}
                </button>
            </form>
        </div>
    </div>;
}
