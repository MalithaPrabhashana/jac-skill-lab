impl AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has joining: bool = False;
    has username: str = "";
    has password: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        busy = True;
        error = "";
        try {
            asks: any = await sign_in_asks();
            wanted = "register" if joining else "login";
            action: any = [a for a in asks.actions if a.name == wanted][0];
            await sign_in_with(
                action, {"username": username.strip().lower(), "email": "", "password": password}
            );
            await on_done();
        } except RemoteError as err {
            error = said(err);
        } finally {
            busy = False;
        }
    }

    return <main className="auth">
        <section className="auth-pitch">
            <p className="brand"><Mark />StudyGraph</p>
            <h1>Turn your notes into a map of what you know.</h1>
            <p
            >Upload lecture notes, see how the ideas connect, and get quizzed on the ones that need work.</p>
            <svg viewBox="0 0 320 180" className="auth-art" aria-hidden="true">
                <path d="M60 130 150 50 250 80M150 50 170 140 250 80M60 130l110 10" />
                <circle className="weak" cx="60" cy="130" r="16" />
                <circle className="strong" cx="150" cy="50" r="22" />
                <circle className="learning" cx="250" cy="80" r="18" />
                <circle className="strong" cx="170" cy="140" r="13" />
            </svg>
        </section>
        <form className="auth-form card" onSubmit={submit}>
            <h2>{"Create your account" if joining else "Welcome back"}</h2>
            <label>Username
                <input
                    name="username"
                    autoComplete="username"
                    autoCapitalize="none"
                    required
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                /></label>
            <label>Password
                <input
                    name="password"
                    type="password"
                    required
                    minLength={8}
                    value={password}
                    autoComplete={"new-password" if joining else "current-password"}
                    onInput={lambda (e: any) { password = e.target.value; }}
                /></label>
            {<p className="hint">Use at least 8 characters.</p> if joining else None}
            {<Problem text={error} /> if error != "" else None}
            <button className="btn primary" type="submit" disabled={busy}>
                {"One moment…" if busy else ("Sign up" if joining else "Log in")}
            </button>
            <p className="hint">
                {"Already have an account?" if joining else "New here?"}
                <button
                    type="button"
                    className="link"
                    onClick={lambda {
                        joining = not joining;
                        error = "";
                    }}
                >{"Log in" if joining else "Create an account"}</button>
            </p>
        </form>
    </main>;
}

impl Mark -> JsxElement {
    return <svg className="mark" viewBox="0 0 32 32" aria-hidden="true">
        <rect width="32" height="32" rx="8" />
        <path d="M9 21 16 10l7 11" />
        <circle cx="9" cy="21" r="3" />
        <circle cx="16" cy="10" r="3" />
        <circle cx="23" cy="21" r="3" />
    </svg>;
}
