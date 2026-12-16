impl page -> JsxPage {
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
        problem = "";
        busy = True;
        try {
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                given: dict[str, str] = {"username": username.strip(), "password": password};
                if mode == "register" and email.strip() != "" {
                    given["email"] = email.strip();
                }
                await sign_in_with(picked[0], given);
                password = "";
                nxt = window.sessionStorage.getItem("larder-next");
                window.sessionStorage.removeItem("larder-next");
                navigate(nxt if nxt and nxt.startswith("/") and nxt != "/login" else "/");
            }
        } except RemoteError as err {
            problem = str(err.detail);
        }
        busy = False;
    }

    def choose(to: str) {
        mode = to;
        problem = "";
    }

    making = mode == "register";

    return <section className="auth">
        <div className="card auth-card">
            <h1>{"Create your larder" if making else "Welcome back"}</h1>
            <p className="muted">
                {"Keep your recipes, know what they cost and what's in them."
                    if making
                    else "Sign in to your recipes and plans."}
            </p>
            <div className="seg" role="tablist">
                <button
                    type="button"
                    role="tab"
                    className={"seg-btn" + ("" if making else " on")}
                    onClick={lambda { choose("login"); }}
                >Sign in</button>
                <button
                    type="button"
                    role="tab"
                    className={"seg-btn" + (" on" if making else "")}
                    onClick={lambda { choose("register"); }}
                >Create account</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">
                    <span>Username</span>
                    <input
                        name="username"
                        autoComplete="username"
                        value={username}
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </label>
                {<label className="field">
                    <span>Email <em className="muted">(optional)</em></span>
                    <input
                        name="email"
                        type="email"
                        autoComplete="email"
                        value={email}
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </label>
                    if making
                    else None}
                <label className="field">
                    <span>Password</span>
                    <input
                        name="password"
                        type="password"
                        autoComplete={"new-password" if making else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<small className="muted">At least 8 characters.</small> if making else None}
                </label>
                {<div className="error-note" role="alert">
                    <span className="error-icon" aria-hidden="true">!</span>
                    <span className="error-text">{problem}</span>
                </div>
                    if problem != ""
                    else None}
                <button type="submit" className="btn primary" disabled={busy}>
                    {("Creating…" if making else "Signing in…")
                        if busy
                        else ("Create account" if making else "Sign in")}
                </button>
            </form>
        </div>
    </section>;
}
