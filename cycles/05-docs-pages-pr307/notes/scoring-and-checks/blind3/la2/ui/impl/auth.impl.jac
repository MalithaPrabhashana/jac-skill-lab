impl AuthPanel(onDone: Callable[[str], None]) -> JsxElement {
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
            ways = [a for a in asks.actions if a.name == mode];
            if len(ways) == 0 {
                problem = "This server doesn't offer that way of signing in.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": username.strip().lower(), "password": password};
            if mode == "register" and email.strip() != "" {
                given = {**given, "email": email.strip()};
            }
            await sign_in_with(ways[0], given);
            busy = False;
            onDone(username.strip().lower());
        } except RemoteError as err {
            problem = err.detail;
            busy = False;
        }
    }

    return <div className="auth">
        <div className="card">
            <h1>Larder</h1>
            <p className="muted">Your recipes, what they cost, and what's in them.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        problem = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        problem = "";
                    }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                {<label className="field">Email (optional)
                    <input
                        name="email"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    /></label>
                    if mode == "register"
                    else None}
                <label className="field">Password
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<p className="small muted">At least 8 characters.</p>
                    if mode == "register"
                    else None}
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button className="primary" type="submit" disabled={busy}>
                    {("Creating account…" if mode == "register" else "Logging in…")
                        if busy
                        else ("Create account" if mode == "register" else "Log in")}
                </button>
            </form>
        </div>
    </div>;
}
