impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async can with entry {
        if (await signed_in_as()) != "" {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            problem = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                given = {"username": username.strip().lower(), "password": password};
                await sign_in_with(picked[0], given);
                window.location.assign("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <section className="auth-card card">
        <h1>{"Welcome back" if mode == "login" else "Create your larder"}</h1>
        <p className="muted">Keep your recipes, cost them, and plan your week.</p>
        <div className="segmented" role="tablist">
            <button
                className={"seg active" if mode == "login" else "seg"}
                onClick={lambda {
                    mode = "login";
                    problem = "";
                }}
            >Log in</button>
            <button
                className={"seg active" if mode == "register" else "seg"}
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
            <label className="field">Password
                <input
                    name="password"
                    type="password"
                    autoComplete={"current-password" if mode == "login" else "new-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                /></label>
            <ErrorBox message={problem} />
            <button className="btn primary" type="submit" disabled={busy}>
                {("Logging in…" if mode == "login" else "Creating account…")
                    if busy
                    else ("Log in" if mode == "login" else "Sign up")}
            </button>
        </form>
    </section>;
}
