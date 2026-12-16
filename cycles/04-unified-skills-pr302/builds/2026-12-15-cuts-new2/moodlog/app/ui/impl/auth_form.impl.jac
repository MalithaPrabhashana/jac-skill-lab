impl AuthForm(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        busy = True;
        try {
            asks: any = await sign_in_asks();
            wanted = "register" if mode == "register" else "login";
            actions = [a for a in asks.actions if a.name == wanted];
            if not actions {
                problem = "this app does not offer that way of signing in";
            } else {
                given: dict[str, str] = {"username": username.strip(), "password": password};
                if mode == "register" and email.strip() != "" {
                    given["email"] = email.strip();
                }
                await sign_in_with(actions[0], given);
                password = "";
                await onDone();
            }
        } except RemoteError as err {
            problem = problem_text(err);
        }
        busy = False;
    }

    def switch_to(m: str) {
        mode = m;
        problem = "";
    }

    return <section className="card auth">
        <div className="tabs">
            <button
                type="button"
                className={"tab on" if mode == "login" else "tab"}
                onClick={lambda { switch_to("login"); }}
            >Log in</button>
            <button
                type="button"
                className={"tab on" if mode == "register" else "tab"}
                onClick={lambda { switch_to("register"); }}
            >Sign up</button>
        </div>
        <form onSubmit={submit}>
            <label>Username
                <input
                    name="username"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                    required={True}
                /></label>
            {<label>Email (optional)
                <input
                    name="email"
                    type="email"
                    autoComplete="email"
                    value={email}
                    onInput={lambda (e: any) { email = e.target.value; }}
                /></label>
                if mode == "register"
                else None}
            <label>Password
                <input
                    name="password"
                    type="password"
                    autoComplete={"new-password" if mode == "register" else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                    required={True}
                /></label>
            {<p className="hint">At least 8 characters.</p> if mode == "register" else None}
            {<p className="error" role="alert">{problem}</p> if problem != "" else None}
            <button type="submit" className="primary" disabled={busy}>
                {"Create account" if mode == "register" else "Log in"}
            </button>
        </form>
    </section>;
}
