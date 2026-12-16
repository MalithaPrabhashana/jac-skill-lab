impl AuthScreen(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        name = username.strip().lower();
        if len(name) < 3 {
            error = "Usernames are at least 3 characters: letters, digits, '.', '_' or '-'.";
            return;
        }
        if len(password) < 8 {
            error = "Passwords are at least 8 characters.";
            return;
        }
        error = "";
        busy = True;
        try {
            asks: any = await sign_in_asks();
            ways = [a for a in asks.actions if a.name == mode];
            if len(ways) == 0 {
                error = "Signing in is not available right now.";
                busy = False;
                return;
            }
            await sign_in_with(ways[0], {"username": name, "password": password});
            busy = False;
            await onDone();
        } except RemoteError as ex {
            error = ex.detail;
            busy = False;
        }
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <div className="brand"><span className="brand-mark">SG</span>StudyGraph</div>
            <p
                className="muted"
            >Turn your lecture notes into a knowledge graph, quizzes that target your weak spots, and a tutor that answers from your own notes.</p>
            <div className="auth-tabs" role="tablist">
                <button
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                    type="button"
                >Log in</button>
                <button
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                    type="button"
                >Sign up</button>
            </div>
            <form onSubmit={submit}>
                <label className="field">
                    <span>Username</span>
                    <input
                        className="input"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                        placeholder="e.g. alex_k"
                    />
                </label>
                <label className="field">
                    <span>Password</span>
                    <input
                        className="input"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                        placeholder="At least 8 characters"
                    />
                </label>
                {<div className="error-box small" role="alert">
                    <div className="msg">{error}</div>
                </div>
                    if error != ""
                    else None}
                <div style={{"height": "0.8rem"}}></div>
                <button className="btn primary block" type="submit" disabled={busy}>
                    {<span className="spinner"></span> if busy else None}
                    {"Log in" if mode == "login" else "Create account"}
                </button>
            </form>
        </div>
    </div>;
}
