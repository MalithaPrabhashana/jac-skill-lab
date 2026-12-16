impl AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks: any = await sign_in_asks();
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                problem = "Signing in is not available right now.";
            } else {
                given: dict[str, str] = {"username": username.strip(), "password": password};
                if mode == "register" and email.strip() != "" {
                    given = {**given, "email": email.strip()};
                }
                await sign_in_with(chosen, given);
                await on_done();
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card auth-card">
            <h1>Larder</h1>
            <p className="muted">Your recipes, what they cost, and what is in them.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    role="tab"
                    className={"on" if mode == "login" else ""}
                    aria-selected={mode == "login"}
                    onClick={lambda {
                        mode = "login";
                        problem = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    role="tab"
                    className={"on" if mode == "register" else ""}
                    aria-selected={mode == "register"}
                    onClick={lambda {
                        mode = "register";
                        problem = "";
                    }}
                >Sign up</button>
            </div>
            <form onSubmit={submit}>
                <div className="field">
                    <label htmlFor="auth-user">Username</label>
                    <input
                        id="auth-user"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </div>
                {<div className="field">
                    <label htmlFor="auth-email">Email <span
                            className="muted"
                        >(optional)</span></label>
                    <input
                        id="auth-email"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </div>
                    if mode == "register"
                    else None}
                <div className="field">
                    <label htmlFor="auth-pass">Password</label>
                    <input
                        id="auth-pass"
                        type="password"
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<p className="muted small-text">At least 8 characters.</p>
                        if mode == "register"
                        else None}
                </div>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button type="submit" className="primary" disabled={busy} style={{"width": "100%"}}>
                    {("Working…" if busy else ("Log in" if mode == "login" else "Create account"))}
                </button>
            </form>
        </div>
    </div>;
}
