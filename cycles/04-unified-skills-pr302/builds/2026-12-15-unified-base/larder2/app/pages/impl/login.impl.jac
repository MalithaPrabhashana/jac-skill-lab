impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        name = username.strip().lower();
        if name == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            error = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            ways = [a for a in asks.actions if a.name == mode];
            await sign_in_with(ways[0], {"username": name, "password": password});
            password = "";
            navigate("/");
        } except RemoteError as err {
            error = problem(err);
        }
        busy = False;
    }

    return <div className="auth-wrap">
        <div className="card">
            <h1>Welcome to Larder</h1>
            <p
                className="sub"
                style={{"marginBottom": "1rem"}}
            >Your recipes, what they cost, and what they contain.</p>
            <div className="tabs" role="tablist">
                <button
                    role="tab"
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Log in</button>
                <button
                    role="tab"
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        error = "";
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
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<p
                    className="muted small-text"
                    style={{"margin": 0}}
                >3 to 32 letters, digits, '.', '_' or '-'. Password of 8 characters or more.</p>
                    if mode == "register"
                    else None}
                {<ErrorBox message={error} /> if error != "" else None}
                <button className="primary" type="submit" disabled={busy}>
                    {"Please wait…"
                        if busy
                        else ("Create account" if mode == "register" else "Log in")}
                </button>
            </form>
        </div>
    </div>;
}
