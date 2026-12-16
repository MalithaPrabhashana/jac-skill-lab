impl page -> JsxPage {
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has busy: bool = False;

    async can with entry {
        if await signed_in_as() != "" {
            navigate("/");
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        error = "";
        if username.strip() == "" or password == "" {
            error = "Enter a username and a password.";
            return;
        }
        busy = True;
        try {
            asks = await sign_in_asks();
            wanted = "register" if mode == "register" else "login";
            picked: any = None;
            for a in asks.actions {
                if a.name == wanted {
                    picked = a;
                }
            }
            if picked is None {
                error = "Signing in is not available right now.";
            } else {
                await sign_in_with(
                    picked, {"username": username.strip(), "email": "", "password": password}
                );
                navigate("/");
            }
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    making = mode == "register";
    return <section className="auth">
        <div className="auth-card card">
            <div className="auth-head">
                <span className="mark big" aria-hidden="true">L</span>
                <h1>Larder</h1>
                <p className="muted">Your recipes, what they cost, and what's in them.</p>
            </div>
            <div className="seg" role="tablist">
                <button
                    role="tab"
                    aria-selected={not making}
                    className={"seg-btn" + ("" if making else " on")}
                    onClick={lambda {
                        mode = "login";
                        error = "";
                    }}
                >Sign in</button>
                <button
                    role="tab"
                    aria-selected={making}
                    className={"seg-btn" + (" on" if making else "")}
                    onClick={lambda {
                        mode = "register";
                        error = "";
                    }}
                >Create account</button>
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
                        autoComplete={"new-password" if making else "current-password"}
                        value={password}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </label>
                {<p className="alert error" role="alert">{error}</p> if error != "" else None}
                <button className="primary wide" type="submit" disabled={busy}>
                    {("Creating…" if making else "Signing in…")
                        if busy
                        else ("Create account" if making else "Sign in")}
                </button>
            </form>
        </div>
    </section>;
}
