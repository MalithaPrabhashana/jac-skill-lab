impl Welcome(onEnter: Callable[[], Coroutine[any, any, None]], problem: str) -> JsxElement {
    return <section className="welcome">
        <div className="welcome-faces" aria-hidden="true">😣 😕 😐 🙂 😄</div>
        <h1>A short journal of how your days feel</h1>
        <p>
            Write one entry a day: a mood from 1 to 5, a few tags and a note in Markdown. Moodlog
            lists your entries and charts your mood over the last 30 days. Only you can see them.
        </p>
        <div className="actions center">
            <button type="button" className="primary" onClick={onEnter}>Sign up</button>
            <button type="button" className="ghost" onClick={onEnter}>Log in</button>
        </div>
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
    </section>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has problem: str = "";

    async can with entry {
        try {
            who = await signed_in_as();
        } except RemoteError as e {
            problem = f"Moodlog's server could not be reached: {e.detail}";
        }
        checked = True;
    }

    async def enter {
        problem = "";
        try {
            if await sign_in() {
                who = await signed_in_as();
            }
        } except RemoteError as e {
            problem = e.detail;
        }
    }

    async def leave {
        try {
            await sign_out();
        } except RemoteError {
            problem = "";
        }
        who = "";
        navigate("/");
    }

    content = (
        <Outlet />
            if who != ""
            else (
                <Welcome onEnter={enter} problem={problem} />
                    if checked
                    else <p className="muted loading">Loading…</p>
            )
    );

    return <div className="shell">
        <header className="bar">
            <Link to="/" className="brand"><span aria-hidden="true">🙂</span> Moodlog</Link>
            {<nav>
                <Link to="/">Entries</Link>
                <Link to="/new" className="button primary small">New entry</Link>
                <span className="who" title="Signed in">{who}</span>
                <button type="button" className="ghost small" onClick={leave}>Log out</button>
            </nav>
                if who != ""
                else None}
        </header>
        <main className="content">{content}</main>
    </div>;
}
