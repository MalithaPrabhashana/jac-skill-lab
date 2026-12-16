impl Sidebar(who: str, onSignedOut: Callable[[], None]) -> JsxElement {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has adding: bool = False;
    has menu_open: bool = False;
    has listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path: str = loc.pathname;

    async def load {
        try {
            courses = await list_courses();
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        try {
            made = await create_course(name);
            draft = "";
            adding = False;
            menu_open = False;
            emit("sg:courses");
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def leave {
        await sign_out();
        navigate("/");
        onSignedOut();
    }

    async can with entry {
        listener.current = lambda (e: any) { asyncio.create_task(load()); };
        window.addEventListener("sg:courses", listener.current);
        await load();
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    return <>
        <header className="topbar">
            <button
                className="icon-btn"
                aria-label="Open menu"
                onClick={lambda { menu_open = not menu_open; }}
            >☰</button>
            <Link to="/" className="brand"><span className="brand-mark">◉</span> StudyGraph</Link>
            <ThemeToggle />
        </header>
        <div
            className={"scrim" + (" show" if menu_open else "")}
            onClick={lambda { menu_open = False; }}
        ></div>
        <aside className={"sidebar" + (" open" if menu_open else "")}>
            <div className="sidebar-head">
                <Link to="/" className="brand" onClick={lambda { menu_open = False; }}><span
                        className="brand-mark"
                    >◉</span> StudyGraph</Link>
                <ThemeToggle />
            </div>
            <div className="sidebar-section">
                <div className="sidebar-label">Courses</div>
                {<div className="sidebar-muted">Loading…</div> if loading else None}
                {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
                {<div className="sidebar-muted">No courses yet.</div>
                    if not loading and len(courses) == 0 and error == ""
                    else None}
                <nav className="course-list">
                    {[
                        <Link
                            key={c.id}
                            to={f"/course/{c.id}/notes"}
                            className={"course-link" + (" active" if path.startswith(f"/course/{c.id}/") else "")}
                            onClick={lambda { menu_open = False; }}
                        >
                            <span
                                className={"dot " + ("dot-new" if c.concepts == 0 else ("dot-strong" if c.mastery >= 0.75 else ("dot-learning" if c.mastery >= 0.4 else "dot-weak")))}
                            ></span>
                            <span className="course-name">{c.name}</span>
                            <span className="course-meta">{c.notes}</span>
                        </Link>
                        for c in courses
                    ]}
                </nav>
                {<form className="add-course" onSubmit={add}>
                    <input
                        autoFocus
                        value={draft}
                        placeholder="e.g. Biology 101"
                        maxLength={80}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    />
                    <div className="row">
                        <button className="btn btn-primary btn-small" type="submit">Add</button>
                        <button
                            className="btn btn-ghost btn-small"
                            type="button"
                            onClick={lambda {
                                adding = False;
                                draft = "";
                            }}
                        >Cancel</button>
                    </div>
                </form>
                    if adding
                    else <button
                        className="btn btn-ghost btn-wide add-btn"
                        onClick={lambda { adding = True; }}
                    >+ New course</button>}
            </div>
            <div className="sidebar-foot">
                <div className="who">
                    <span className="avatar">{who[:1].upper()}</span>
                    <span className="who-name">{who}</span>
                </div>
                <button className="btn btn-ghost btn-small" onClick={leave}>Log out</button>
            </div>
        </aside>
    </>;
}
