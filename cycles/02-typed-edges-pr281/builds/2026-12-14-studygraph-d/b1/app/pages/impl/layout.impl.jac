impl layout -> JsxLayout {
    has ready: bool = False;
    has user: str = "";
    has courses: list[CourseInfo] = [];
    has load_error: str = "";
    has menu_open: bool = False;
    has adding: bool = False;
    has new_name: str = "";
    has add_error: str = "";
    has theme: str = "light";
    has listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path: str = loc.pathname;
    parts = path.split("/");
    active = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    async def refresh {
        try {
            got = await list_courses();
            courses = got;
            load_error = "";
        } except RemoteError as e {
            load_error = e.detail;
        }
    }

    async def check {
        who: str = await signed_in_as();
        user = who;
        ready = True;
        if who != "" {
            await refresh();
        }
    }

    def set_theme(name: str) {
        document.documentElement.setAttribute("data-theme", name);
        localStorage.setItem("sg_theme", name);
        theme = name;
    }

    async def leave {
        await sign_out();
        user = "";
        courses = [];
        navigate("/");
    }

    async def add_course(e: any) {
        e.preventDefault();
        try {
            made = await create_course(new_name, "");
            new_name = "";
            adding = False;
            add_error = "";
            await refresh();
            menu_open = False;
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            add_error = err.detail;
        }
    }

    async can with entry {
        saved: any = localStorage.getItem("sg_theme");
        prefers_dark: bool = window.matchMedia("(prefers-color-scheme: dark)").matches;
        start = "dark" if saved == "dark" or (saved != "light" and prefers_dark) else "light";
        document.documentElement.setAttribute("data-theme", start);
        theme = start;
        listener.current = lambda (e: any) { asyncio.create_task(refresh()); };
        window.addEventListener("sg:courses", listener.current);
        await check();
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    if not ready {
        return <div className="auth-wrap"><Loading text="Starting StudyGraph…" /></div>;
    }
    if user == "" {
        return <AuthScreen on_done={check} />;
    }

    return <div className="shell">
        <div
            className={"scrim open" if menu_open else "scrim"}
            onClick={lambda { menu_open = False; }}
        />
        <aside className={"sidebar open" if menu_open else "sidebar"} aria-label="Courses">
            <Link
                to="/"
                className="brand"
                onClick={lambda { menu_open = False; }}
                style={{"color": "inherit", "textDecoration": "none"}}
            ><span className="brand-mark">◆</span>StudyGraph
            </Link>
            <Link
                to="/"
                className={"course-link active" if path == "/" else "course-link"}
                onClick={lambda { menu_open = False; }}
                style={{"margin": "0 8px"}}
            ><span aria-hidden="true">📊</span><span className="name">Dashboard</span></Link>
            <div className="side-section">Courses</div>
            <nav className="course-list">
                {[
                    <Link
                        key={c.id}
                        to={f"/course/{c.id}/notes"}
                        className={"course-link active" if c.id == active else "course-link"}
                        onClick={lambda { menu_open = False; }}
                    >
                        <span
                            className={"dot " + (level_of(c.mastery) if c.concept_count > 0 else "")}
                        />
                        <span className="name">{c.name}</span>
                        <span className="count">{c.concept_count}</span>
                    </Link>
                    for c in courses
                ]}
                {<p className="muted small" style={{"padding": "6px 10px"}}>No courses yet.</p>
                    if not courses and load_error == ""
                    else None}
                {<ErrorBox message={load_error} on_retry={refresh} /> if load_error != "" else None}
                {<form
                    onSubmit={add_course}
                    className="stack"
                    style={{"padding": "8px 4px", "gap": "6px"}}
                >
                    <input
                        value={new_name}
                        placeholder="Course name, e.g. Biology 101"
                        autoFocus={True}
                        onInput={lambda (e: any) { new_name = e.target.value; }}
                        aria-label="New course name"
                    />
                    {<span className="small" style={{"color": "var(--danger)"}}>{add_error}</span>
                        if add_error != ""
                        else None}
                    <div className="row">
                        <button className="btn primary small" type="submit">Create</button>
                        <button
                            className="btn ghost small"
                            type="button"
                            onClick={lambda {
                                adding = False;
                                add_error = "";
                            }}
                        >Cancel</button>
                    </div>
                </form>
                    if adding
                    else <button
                        className="btn ghost"
                        style={{"justifyContent": "flex-start", "margin": "6px 2px"}}
                        onClick={lambda { adding = True; }}
                    >＋ New course</button>}
            </nav>
            <div className="side-foot">
                <div className="row between">
                    <span className="small muted">Signed in as <b>{user}</b></span>
                    <button
                        className="btn ghost icon"
                        onClick={lambda { set_theme("light" if theme == "dark" else "dark"); }}
                        aria-label="Switch light or dark mode"
                        title="Switch light or dark mode"
                    >{"☀️" if theme == "dark" else "🌙"}</button>
                </div>
                <button className="btn small" onClick={leave}>Log out</button>
            </div>
        </aside>
        <div className="main">
            <header className="topbar"><button
                    className="btn ghost icon"
                    onClick={lambda { menu_open = True; }}
                    aria-label="Open menu"
                >☰</button><span
                    className="brand-mark"
                    style={{"width": "26px", "height": "26px"}}
                >◆</span>StudyGraph
            </header>
            <main className="content"><Outlet /></main>
        </div>
    </div>;
}
