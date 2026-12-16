impl layout -> JsxLayout {
    has ready: bool = False;
    has who: str = "";
    has courses: list[CourseCard] = [];
    has problem: str = "";
    has open: bool = False;

    has listener: Ref[any] = Ref(None);

    path = useLocation().pathname;

    async def enter {
        problem = "";
        try {
            who = await signed_in_as();
            ready = True;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async def leave {
        try {
            await sign_out();
        } finally {
            window.location.assign("/");
        }
    }

    async can with entry {
        await enter();
    }

    async def refresh {
        if who == "" {
            return;
        }
        try {
            fresh: list[CourseCard] = await list_courses();
            courses = fresh;
            problem = "";
        } except RemoteError as e {
            problem = told(e);
        }
    }

    can with entry {
        listener.current = refresh;
        window.addEventListener("courses-changed", listener.current);
    }

    can with exit {
        window.removeEventListener("courses-changed", listener.current);
    }

    async can with [who, path] entry {
        open = False;
        await refresh();
    }

    if not ready {
        return <main className="splash">
            {<Problem message={problem} onRetry={enter} />
                if problem != ""
                else <Busy label="Opening StudyGraph" />}
        </main>;
    }
    if who == "" {
        return <SignIn onDone={enter} />;
    }
    return <div className="shell">
        <header className="topbar">
            <button
                className="quiet square"
                aria-label="Courses"
                aria-expanded={open}
                onClick={lambda { open = not open; }}
            ><Icon name={"close" if open else "menu"} /></button>
            <Link to="/"><Brand /></Link>
        </header>
        <aside className={"sidebar open" if open else "sidebar"}>
            <Link to="/" className="home"><Brand /></Link>
            <nav aria-label="Courses">
                <h2>Courses</h2>
                {[
                    <Link
                        key={c.id}
                        to={f"/course/{c.id}/notes"}
                        className={"course-link here" if path.startswith(f"/course/{c.id}/") else "course-link"}
                    >
                        <span>{c.name}</span>
                        {(
                            <span className="due" title={f"{c.due} concepts due for review"}>
                                {c.due}
                            </span>
                                if c.due > 0
                                else None
                        )}
                    </Link>
                    for c in courses
                ]}
                {<p className="hint">No courses yet.</p>
                    if courses == [] and problem == ""
                    else None}
                {<Problem message={problem} /> if problem != "" else None}
                <Link to="/" className="course-link add"><Icon name="plus" />New course</Link>
            </nav>
            <footer>
                <ThemeToggle />
                <button className="quiet wide" onClick={leave}>
                    <Icon name="exit" />
                    {f"Log out {who}"}
                </button>
            </footer>
        </aside>
        <main className="main"><Outlet /></main>
    </div>;
}
