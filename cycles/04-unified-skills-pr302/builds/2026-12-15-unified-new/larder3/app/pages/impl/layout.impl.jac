impl NavLink(to: str, label: str, current: str) -> JsxElement {
    on = current == to or (to != "/" and current.startswith(to));
    return <Link to={to} className={"active" if on else ""}>{label}</Link>;
}

impl layout -> JsxLayout {
    has ready: bool = False;
    has who: str = "";
    has mode: str = "login";
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;
    has theme: str = "";

    loc = useLocation();
    path = loc.pathname;

    async can with entry {
        saved = window.localStorage.getItem("larder_theme");
        theme = saved or "";
        try {
            who = await signed_in_as();
        } except RemoteError as err {
            who = "";
        }
        ready = True;
    }

    def toggle_theme {
        current = theme;
        if current == "" {
            current = "dark"
                if window.matchMedia("(prefers-color-scheme: dark)").matches
                else "light";
        }
        chosen = "light" if current == "dark" else "dark";
        document.documentElement.dataset.theme = chosen;
        window.localStorage.setItem("larder_theme", chosen);
        theme = chosen;
    }

    async def submit(e: any) {
        e.preventDefault();
        name = username.strip();
        if name == "" or password == "" {
            problem = "Enter a username and a password.";
            return;
        }
        busy = True;
        problem = "";
        try {
            asks = await sign_in_asks();
            wanted = "register" if mode == "signup" else "login";
            chosen = [a for a in asks.actions if a.name == wanted];
            if len(chosen) == 0 {
                problem = "This server doesn't offer that way of signing in.";
            } else {
                await sign_in_with(chosen[0], {"username": name, "password": password});
                who = await signed_in_as();
                password = "";
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    async def leave {
        try {
            await sign_out();
        } except RemoteError as err {
            problem = err.detail;
        }
        who = "";
        mode = "login";
    }

    if not ready {
        return <div className="auth-wrap">
            <div className="loading"><span className="spinner" />Opening your larder…</div>
        </div>;
    }

    if who == "" {
        return <div className="auth-wrap">
            <div className="card auth-card">
                <div className="brand" style={{"marginBottom": "6px"}}><span
                        className="brand-mark"
                    >L</span>Larder</div>
                <p
                    className="sub"
                    style={{"marginBottom": "16px"}}
                >Your recipes, what they cost, and what's in them.</p>
                <div className="tabs">
                    <button
                        type="button"
                        className={"on" if mode == "login" else ""}
                        onClick={lambda {
                            mode = "login";
                            problem = "";
                        }}
                    >Log in</button>
                    <button
                        type="button"
                        className={"on" if mode == "signup" else ""}
                        onClick={lambda {
                            mode = "signup";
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
                            autoComplete={"new-password" if mode == "signup" else "current-password"}
                            value={password}
                            onInput={lambda (e: any) { password = e.target.value; }}
                        /></label>
                    {<p
                        className="hint"
                        style={{"margin": "0"}}
                    >3 to 32 lowercase letters, digits, '.', '_' or '-'. Password: at least 8 characters.</p>
                        if mode == "signup"
                        else None}
                    {<div className="notice error" role="alert">{problem}</div>
                        if problem != ""
                        else None}
                    <button type="submit" disabled={busy}>
                        {("Creating account…" if mode == "signup" else "Logging in…")
                            if busy
                            else ("Create account" if mode == "signup" else "Log in")}
                    </button>
                </form>
            </div>
            <button
                type="button"
                className="ghost small"
                style={{"position": "fixed", "top": "12px", "right": "12px"}}
                onClick={toggle_theme}
            >Theme</button>
        </div>;
    }

    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span className="brand-mark">L</span>Larder</Link>
                <nav className="nav">
                    <NavLink to="/" label="Larder" current={path} />
                    <NavLink to="/recipes" label="Recipes" current={path} />
                    <NavLink to="/import" label="Import with AI" current={path} />
                    <NavLink to="/plan" label="Week plan" current={path} />
                    <NavLink to="/shopping" label="Shopping list" current={path} />
                </nav>
                <div className="who">
                    <button
                        type="button"
                        className="ghost small"
                        onClick={toggle_theme}
                        title="Switch light or dark"
                    >{"☀︎" if theme == "dark" else "☾"} Theme</button>
                    <span>{who}</span>
                    <button type="button" className="ghost small" onClick={leave}>Log out</button>
                </div>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}
