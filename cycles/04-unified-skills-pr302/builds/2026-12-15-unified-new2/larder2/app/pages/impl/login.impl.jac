impl page -> JsxPage {
    has mode: str = "login";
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
            ways = [a for a in asks.actions if a.name == mode];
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

    making = mode == "register";

    return <section className="auth">
        <div className="card auth-card">
            <h1>{"Create your larder" if making else "Welcome back"}</h1>
            <p className="muted">
                {"Keep your recipes, know what they cost and what's in them."
                    if making
                    else "Log in to your recipes and plans."}
            </p>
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
                        autoComplete={"new-password" if making else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                    {<small className="muted">At least 8 characters.</small> if making else None}
                </label>
                {<p className="error" role="alert">{problem}</p> if problem != "" else None}
                <button type="submit" className="primary" disabled={busy}>
                    {"Working…" if busy else ("Sign up" if making else "Log in")}
                </button>
            </form>
            <p className="switch">
                {"Already have an account?" if making else "New to Larder?"}
                <button
                    className="link"
                    onClick={lambda {
                        mode = "login" if making else "register";
                        problem = "";
                    }}
                >{"Log in" if making else "Sign up"}</button>
            </p>
        </div>
    </section>;
}
