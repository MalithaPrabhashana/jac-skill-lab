impl initial_theme -> str {
    saved: any = localStorage.getItem("sg-theme");
    if saved == "dark" or saved == "light" {
        return str(saved);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl CourseForm(on_close: any, on_created: any) -> JsxElement {
    has name: str = "";
    has description: str = "";
    has busy: bool = False;
    has error: str = "";

    async def submit(e: any) {
        e.preventDefault();
        if name.strip() == "" {
            error = "Give the course a name.";
            return;
        }
        busy = True;
        error = "";
        try {
            made: CourseInfo = await create_course(name.strip(), description.strip());
            busy = False;
            await on_created(made);
        } except RemoteError as err {
            busy = False;
            error = error_text(err);
        }
    }

    return <div className="modal-backdrop" onClick={on_close}>
        <form
            className="modal card"
            onSubmit={submit}
            onClick={lambda (e: any) { e.stopPropagation(); }}
        >
            <div className="modal-head">
                <h2>New course</h2>
                <button
                    type="button"
                    className="icon-btn"
                    onClick={on_close}
                    aria-label="Close"
                >✕</button>
            </div>
            <label className="field">
                <span>Course name</span>
                <input
                    autoFocus={True}
                    value={name}
                    maxLength={80}
                    onInput={lambda (e: any) { name = e.target.value; }}
                    placeholder="e.g. Biology 101"
                />
            </label>
            <label className="field">
                <span>Description <em>(optional)</em></span>
                <input
                    value={description}
                    maxLength={300}
                    onInput={lambda (e: any) { description = e.target.value; }}
                    placeholder="What is this course about?"
                />
            </label>
            {<p className="form-error" role="alert">{error}</p> if error != "" else None}
            <div className="modal-actions">
                <button type="button" className="btn btn-ghost" onClick={on_close}>Cancel</button>
                <button type="submit" className="btn btn-primary" disabled={busy}>
                    {"Creating…" if busy else "Create course"}
                </button>
            </div>
        </form>
    </div>;
}

impl layout -> JsxLayout {
    has theme: str = initial_theme();
    has auth: str = "checking";
    has who: str = "";
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has creating: bool = False;
    has nav_open: bool = False;
    has refresh_listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path = str(loc.pathname);

    async def load_courses {
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    async def check_auth {
        ok = await signed_in();
        if ok {
            name = await signed_in_name();
            who = name;
            auth = "in";
            await load_courses();
        } else {
            auth = "out";
        }
    }

    async def after_sign_in {
        await check_auth();
        navigate("/");
    }

    async def leave {
        await sign_out();
        courses = [];
        auth = "out";
        navigate("/");
    }

    async def created(c: CourseInfo) {
        creating = False;
        nav_open = False;
        await load_courses();
        navigate("/course/" + c.id);
    }

    def flip_theme {
        theme = "light" if theme == "dark" else "dark";
    }

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("sg-theme", theme);
    }

    async can with entry {
        await check_auth();
    }

    can with entry {
        refresh_listener.current = {
            "courses": lambda (e: any) { asyncio.create_task(load_courses()); },
            "create": lambda (e: any) { creating = True; },
        };
        window.addEventListener("sg:courses", refresh_listener.current["courses"]);
        window.addEventListener("sg:new-course", refresh_listener.current["create"]);
    }

    can with exit {
        window.removeEventListener("sg:courses", refresh_listener.current["courses"]);
        window.removeEventListener("sg:new-course", refresh_listener.current["create"]);
    }

    can with [path] entry {
        nav_open = False;
    }

    if auth == "checking" {
        return <div className="boot"><Spinner label="Opening StudyGraph…" /></div>;
    }
    if auth == "out" {
        return <AuthScreen on_done={after_sign_in} theme={theme} on_theme={flip_theme} />;
    }

    return <div className={"shell" + (" nav-open" if nav_open else "")}>
        <aside className="sidebar" aria-label="Courses">
            <div className="sidebar-top">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                    >◆</span> StudyGraph</Link>
                <button
                    className="icon-btn only-mobile"
                    onClick={lambda { nav_open = False; }}
                    aria-label="Close menu"
                >✕</button>
            </div>
            <Link to="/" className={"nav-item" + (" active" if path == "/" else "")}><span
                    className="nav-icon"
                >▦</span> Overview</Link>
            <div className="sidebar-label">
                <span>My courses</span>
                <button
                    className="icon-btn small"
                    onClick={lambda { creating = True; }}
                    aria-label="New course"
                    title="New course"
                >＋</button>
            </div>
            <nav className="course-list">
                {<div className="sidebar-note"><Spinner label="Loading courses…" /></div>
                    if loading
                    else None}
                {<div className="sidebar-note error-text">{error} <button
                        className="link-btn"
                        onClick={load_courses}
                    >Retry</button></div>
                    if error != ""
                    else None}
                {<div className="sidebar-note muted">No courses yet.</div>
                    if not loading and error == "" and len(courses) == 0
                    else None}
                {[
                    <Link
                        key={c.id}
                        to={"/course/" + c.id}
                        className={"nav-item course-item" + (" active" if path.startswith("/course/" + c.id) else "")}
                    >
                        <span
                            className={"dot " + mastery_band(c.mastery, 1 if c.concept_count > 0 and c.mastery > 0.0 else 0)}
                        ></span>
                        <span className="nav-text">{c.name}</span>
                        {<span className="badge-count" title="Concepts due for review">
                            {c.due_count}
                        </span>
                            if c.due_count > 0
                            else None}
                    </Link>
                    for c in courses
                ]}
            </nav>
            <button
                className="btn btn-secondary btn-block new-course"
                onClick={lambda { creating = True; }}
            >＋ New course</button>
            <div className="sidebar-foot">
                <div className="user-chip">
                    <span className="avatar">{who[:1].upper()}</span>
                    <span className="nav-text">{who}</span>
                </div>
                <div className="foot-actions">
                    <button
                        className="icon-btn"
                        onClick={flip_theme}
                        aria-label="Toggle dark mode"
                        title={"Light mode" if theme == "dark" else "Dark mode"}
                    >{"☀" if theme == "dark" else "☾"}</button>
                    <button className="btn btn-ghost small" onClick={leave}>Log out</button>
                </div>
            </div>
        </aside>
        <div className="scrim" onClick={lambda { nav_open = False; }}></div>
        <div className="main-col">
            <header className="mobile-bar only-mobile">
                <button
                    className="icon-btn"
                    onClick={lambda { nav_open = True; }}
                    aria-label="Open menu"
                >☰</button>
                <span className="brand"><span className="brand-mark">◆</span> StudyGraph</span>
                <button className="icon-btn" onClick={flip_theme} aria-label="Toggle dark mode">
                    {"☀" if theme == "dark" else "☾"}
                </button>
            </header>
            <main className="main"><Outlet /></main>
        </div>
        {<CourseForm on_close={lambda { creating = False; }} on_created={created} />
            if creating
            else None}
    </div>;
}
