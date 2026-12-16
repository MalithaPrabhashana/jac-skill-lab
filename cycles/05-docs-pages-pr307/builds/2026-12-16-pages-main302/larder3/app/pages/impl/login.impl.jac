impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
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
            asks = await sign_in_asks();
            picked = [a for a in asks.actions if a.name == mode];
            if len(picked) == 0 {
                problem = "This server does not offer that way of signing in.";
            } else {
                await sign_in_with(picked[0], {"username": username.strip(), "password": password});
                navigate("/");
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <section className="auth">
        <div className="card">
            <h1>Welcome to Larder</h1>
            <p
                className="sub"
                style={{"marginBottom": "1rem"}}
            >Your recipes, what they cost, and what is in them.</p>
            <div className="tabs" role="tablist">
                <button
                    role="tab"
                    aria-selected={mode == "login"}
                    className={"on" if mode == "login" else ""}
                    onClick={lambda {
                        mode = "login";
                        problem = "";
                    }}
                >Log in</button>
                <button
                    role="tab"
                    aria-selected={mode == "register"}
                    className={"on" if mode == "register" else ""}
                    onClick={lambda {
                        mode = "register";
                        problem = "";
                    }}
                >Sign up</button>
            </div>
            <form className="stack" onSubmit={submit}>
                <label className="field">Username
                    <input
                        value={username}
                        autoComplete="username"
                        onInput={lambda (e: any) { username = e.target.value; }}
                    /></label>
                <label className="field">Password
                    <input
                        type="password"
                        value={password}
                        autoComplete={"new-password" if mode == "register" else "current-password"}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    /></label>
                {<p
                    className="muted"
                    style={{"margin": 0, "fontSize": "0.85rem"}}
                >Usernames are 3 to 32 lowercase letters, digits, dots, dashes or underscores. Passwords need at least 8 characters.</p>
                    if mode == "register"
                    else None}
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button type="submit" className="primary" disabled={busy}>
                    {(
                        "Working…"
                            if busy
                            else ("Create account" if mode == "register" else "Log in")
                    )}
                </button>
            </form>
        </div>
    </section>;
}
