impl Shell(who: str, on_leave: Callable[[], None], children: any) -> JsxElement {
    has courses: list[CourseView] | None = None;
    has error: str = "";
    has shown: bool = False;
    has name: str = "";
    has adding: bool = False;
    has busy: bool = False;
    has refused: str = "";
    has heard: Ref[any] = Ref(None);

    place: any = useLocation();
    path = str(place.pathname);

    async def load {
        try {
            courses = await list_courses(tz());
            error = "";
        } except RemoteError as e {
            error = said(e);
        }
    }

    async def add(e: any) {
        e.preventDefault();
        busy = True;
        refused = "";
        try {
            made: CourseView = await create_course(name);
            name = "";
            adding = False;
            shown = False;
            courses_changed();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            refused = said(err);
        } finally {
            busy = False;
        }
    }

    async def leave {
        await sign_out();
        on_leave();
        navigate("/");
    }

    async can with entry {
        heard.current = lambda { asyncio.create_task(load()); };
        window.addEventListener("studygraph:courses", heard.current);
        await load();
    }

    can with exit {
        window.removeEventListener("studygraph:courses", heard.current);
    }

    return <div className="shell">
        <header className="topbar">
            <button
                className="icon-btn"
                aria-label="Open courses"
                aria-expanded={shown}
                onClick={lambda { shown = True; }}
            ><Icon name="menu" /></button>
            <Link to="/" className="brand"><Mark />StudyGraph</Link>
        </header>
        {<div className="scrim" onClick={lambda { shown = False; }} /> if shown else None}
        <aside className={"sidebar" + (" shown" if shown else "")}>
            <div className="row between">
                <Link to="/" className="brand" onClick={lambda { shown = False; }}><Mark
                    />StudyGraph</Link>
                <button
                    className="icon-btn only-small"
                    aria-label="Close courses"
                    onClick={lambda { shown = False; }}
                ><Icon name="close" /></button>
            </div>
            <nav aria-label="Courses">
                <p className="side-title">Courses</p>
                {<Problem text={error} again={load} /> if error != "" else None}
                {<Spinner /> if courses is None and error == "" else None}
                {<p className="hint">No courses yet. Add one below.</p>
                    if courses is not None and len(courses) == 0
                    else None}
                <ul>
                    {[
                        <li key={c.id}>
                            <Link
                                to={f"/course/{c.id}/notes"}
                                className={"side-link" + (" here" if path.startswith(f"/course/{c.id}/") else "")}
                                onClick={lambda { shown = False; }}
                            >
                                <span>{c.name}</span>
                                {<span className="count" title={f"{c.due} due for review"}>
                                    {c.due}
                                </span>
                                    if c.due > 0
                                    else None}
                            </Link>
                        </li>
                        for c in courses or []
                    ]}
                </ul>
                {<form className="stack tight" onSubmit={add}>
                    <label>Course name<input
                            autoFocus
                            value={name}
                            placeholder="Biology 101"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    {<Problem text={refused} /> if refused != "" else None}
                    <div className="row">
                        <button
                            className="btn primary small"
                            type="submit"
                            disabled={busy}
                        >Add course</button>
                        <button
                            className="btn small"
                            type="button"
                            onClick={lambda {
                                adding = False;
                                refused = "";
                            }}
                        >Cancel</button>
                    </div>
                </form>
                    if adding
                    else <button className="btn wide" onClick={lambda { adding = True; }}><Icon
                            name="plus"
                        />New course</button>}
            </nav>
            <footer>
                <ThemeButton />
                <div className="row between">
                    <span className="who" title={who}>{who}</span>
                    <button className="btn small" onClick={leave}><Icon
                            name="exit"
                        />Log out</button>
                </div>
            </footer>
        </aside>
        <main className="main">{children}</main>
    </div>;
}

impl ThemeButton -> JsxElement {
    has dark: bool = document.documentElement.dataset.theme == "dark";

    return <button
        className="btn small wide"
        onClick={lambda {
            next = "light" if dark else "dark";
            dark = not dark;
            use_theme(next);
        }}
    ><Icon name={"sun" if dark else "moon"} />{"Light mode" if dark else "Dark mode"}</button>;
}

impl use_theme(name: str) {
    document.documentElement.dataset.theme = name;
    __setLocalStorage("studygraph_theme", name);
}

impl first_theme {
    kept = str(__getLocalStorage("studygraph_theme") or "");
    if kept not in ["light", "dark"] {
        kept = "dark" if window.matchMedia("(prefers-color-scheme: dark)").matches else "light";
    }
    document.documentElement.dataset.theme = kept;
}
