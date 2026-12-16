impl AuthScreen(onSignedIn: Callable[[str], None]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has problem: str = "";

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            wanted = "register" if mode == "register" else "login";
            found = [a for a in asks.actions if a.name == wanted];
            if len(found) == 0 {
                problem = "This server does not allow that right now.";
            } else {
                given = {"username": username.strip(), "password": password};
                if mode == "register" and email.strip() != "" {
                    given["email"] = email.strip();
                }
                await sign_in_with(found[0], given);
                who = await signed_in_as();
                onSignedIn(who);
            }
        } except RemoteError as err {
            problem = str(err.detail);
        } except Exception as err {
            problem = "Could not reach the server. Check your connection and try again.";
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <form className="card auth-card stack" onSubmit={submit}>
            <div className="brand"><span className="brand-mark">◆</span>StudyGraph</div>
            <p
                className="muted"
            >Turn your lecture notes into a knowledge graph, quizzes and a tutor that knows your notes.</p>
            <div className="auth-switch">
                <button
                    type="button"
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        problem = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        problem = "";
                    }}
                >Sign up</button>
            </div>
            <label className="field">Username
                <input
                    className="input"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                /></label>
            {<label className="field">Email (optional)
                <input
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
            {<p
                className="small muted"
            >At least 8 characters. Usernames use letters, digits, '.', '_' or '-'.</p>
                if mode == "register"
                else None}
            {<div className="error-box" role="alert"><span className="msg">{problem}</span></div>
                if problem != ""
                else None}
            <button className="btn primary" type="submit" disabled={busy}>
                {<span className="spinner"></span> if busy else None}
                {"Create account" if mode == "register" else "Log in"}
            </button>
        </form>
    </div>;
}
