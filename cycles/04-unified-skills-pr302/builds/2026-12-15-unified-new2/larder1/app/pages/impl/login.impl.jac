impl page -> JsxPage {
    has making: bool = False;
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            wanted = "register" if making else "login";
            ways = [a for a in asks.actions if a.name == wanted];
            await sign_in_with(ways[0], {"username": username.strip(), "password": password});
            navigate("/");
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <section className="card login">
        <h1 className="brand big">Larder</h1>
        <p className="muted">Your recipes, what they cost, and what's in them.</p>
        <div className="seg">
            <button
                className={"" if making else "on"}
                onClick={lambda {
                    making = False;
                    problem = "";
                }}
            >Log in</button>
            <button
                className={"on" if making else ""}
                onClick={lambda {
                    making = True;
                    problem = "";
                }}
            >Sign up</button>
        </div>
        <form onSubmit={submit} className="stack">
            <label>Username
                <input
                    name="username"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                /></label>
            <label>Password
                <input
                    name="password"
                    type="password"
                    autoComplete={"new-password" if making else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                /></label>
            {<p className="hint">At least 8 characters.</p> if making else None}
            <ErrorBox message={problem} />
            <button type="submit" className="primary" disabled={busy}>
                {("Creating…" if making else "Logging in…")
                    if busy
                    else ("Create account" if making else "Log in")}
            </button>
        </form>
    </section>;
}
