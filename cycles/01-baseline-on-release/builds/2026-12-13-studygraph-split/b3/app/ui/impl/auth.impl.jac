impl AuthScreen(done: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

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
            given: dict[str, str] = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(chosen, given);
            busy = False;
            await done();
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <div className="brand"><div className="brand-mark">SG</div>StudyGraph</div>
            <p className="muted small" style={{"textAlign": "center"}}>
                Turn your lecture notes into a knowledge graph, quizzes and a tutor.
            </p>
            <div className="seg">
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
                <div className="field">
                    <label htmlFor="u">
                        {"Username" if mode == "register" else "Username or email"}
                    </label>
                    <input
                        id="u"
                        className="input"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </div>
                {<div className="field">
                    <label htmlFor="em">Email (optional)</label>
                    <input
                        id="em"
                        className="input"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </div>
                    if mode == "register"
                    else None}
                <div className="field">
                    <label htmlFor="pw">Password</label>
                    <input
                        id="pw"
                        className="input"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<p
                        className="muted small"
                        style={{"marginTop": "4px"}}
                    >At least 8 characters.</p>
                        if mode == "register"
                        else None}
                </div>
                {<div className="error-box"><span>{error}</span></div> if error != "" else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {<span className="spinner"></span> if busy else None}
                    {"Create account" if mode == "register" else "Log in"}
                </button>
            </form>
        </div>
    </div>;
}
