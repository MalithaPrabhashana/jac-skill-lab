impl AuthCard(onSignedIn: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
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
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                error = "This server doesn't offer that way of signing in.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                await onSignedIn();
            }
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card auth">
            <div className="brand big"><span className="logo">◐</span> Larder</div>
            <p
                className="muted"
            >Your recipes, what they cost, what they contain, and your week's shopping.</p>
            <div className="tabs" role="tablist">
                <button
                    type="button"
                    className={"tab" + (" on" if mode == "login" else "")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    type="button"
                    className={"tab" + (" on" if mode == "register" else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Sign up</button>
            </div>
            <form onSubmit={submit} className="stack">
                <label className="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<p className="hint">At least 8 characters.</p> if mode == "register" else None}
                {<div className="error" role="alert">{error}</div> if error != "" else None}
                <button className="btn primary" type="submit" disabled={busy}>
                    {("Logging in…" if mode == "login" else "Creating account…")
                        if busy
                        else ("Log in" if mode == "login" else "Create account")}
                </button>
            </form>
        </div>
    </div>;
}
