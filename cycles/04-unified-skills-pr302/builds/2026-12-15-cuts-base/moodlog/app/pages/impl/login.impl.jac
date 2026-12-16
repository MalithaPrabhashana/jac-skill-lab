impl page -> JsxPage {
    has signing_up: bool = False;
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        problem = "";
        if username.strip() == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        if signing_up and len(password) < 8 {
            problem = "A password needs at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            want = "register" if signing_up else "login";
            ways = [a for a in asks.actions if a.name == want];
            if len(ways) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                await sign_in_with(
                    ways[0], {"username": username.strip().lower(), "password": password}
                );
                navigate("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <section className="card login">
        <h1>{"Create your Moodlog" if signing_up else "Welcome back"}</h1>
        <p className="muted">A short daily journal of how you feel.</p>
        <form onSubmit={submit}>
            <label className="field">
                <span className="label">Username</span>
                <input
                    name="username"
                    autoComplete="username"
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                />
            </label>
            <label className="field">
                <span className="label">Password</span>
                <input
                    name="password"
                    type="password"
                    autoComplete={"new-password" if signing_up else "current-password"}
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                />
            </label>
            {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
            <button type="submit" className="primary wide" disabled={busy}>
                {"Sign up" if signing_up else "Log in"}
            </button>
        </form>
        <p className="switch">
            {"Already have an account?" if signing_up else "New here?"}
            <button
                type="button"
                className="link"
                onClick={lambda {
                    signing_up = not signing_up;
                    problem = "";
                }}
            >{"Log in" if signing_up else "Sign up"}</button>
        </p>
    </section>;
}
