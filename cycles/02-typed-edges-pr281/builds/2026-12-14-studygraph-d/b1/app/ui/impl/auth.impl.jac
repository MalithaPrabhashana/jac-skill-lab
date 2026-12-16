impl AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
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
        if mode == "register" and len(password) < 8 {
            error = "Choose a password of at least 8 characters.";
            return;
        }
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            actions: list[any] = [a for a in asks.actions if a.name == mode];
            if not actions {
                error = "Signing in is not available right now.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given["email"] = email.strip();
            }
            await sign_in_with(actions[0], given);
            busy = False;
            await on_done();
        } except RemoteError as err {
            error = err.detail or "That didn't work. Check your details and try again.";
            busy = False;
        }
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <div className="brand" style={{"padding": "0 0 6px"}}><span
                    className="brand-mark"
                >◆</span>StudyGraph
            </div>
            <p
                className="muted"
            >Turn your lecture notes into a knowledge graph, quizzes that target your weak spots, and a tutor that only uses your notes.</p>
            <div className="auth-tabs" role="tablist">
                <button
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                    role="tab"
                    type="button"
                >Log in</button>
                <button
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                    role="tab"
                    type="button"
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        value={username}
                        autoComplete="username"
                        placeholder="e.g. alex_smith"
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                {<label className="field">Email (optional)<input
                        type="email"
                        value={email}
                        autoComplete="email"
                        onInput={lambda (e: any) { email = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                <label className="field">Password
                    <input
                        type="password"
                        value={password}
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        placeholder={"At least 8 characters" if mode == "register" else ""}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<div className="error-box" role="alert"><span className="msg">{error}</span></div>
                    if error != ""
                    else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {"Please wait…"
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </div>;
}
