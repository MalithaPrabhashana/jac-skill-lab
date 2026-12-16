impl mastery_tone(m: float, concepts: int) -> str {
    if concepts == 0 {
        return "none";
    }
    if m < 0.4 {
        return "weak";
    }
    if m < 0.75 {
        return "learning";
    }
    return "strong";
}

impl Shell(active: str, version: int, children: any) -> JsxElement {
    has who: str = "";
    has checked: bool = False;
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has newName: str = "";
    has creating: bool = False;
    has createError: str = "";
    has menuOpen: bool = False;
    has theme: str = "light";
    has authVersion: int = 0;

    async def load_courses {
        loading = True;
        error = "";
        try {
            got: list[CourseView] = await list_courses();
            courses = got;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async def check {
        me: str = await signed_in_as();
        who = me;
        checked = True;
        if me != "" {
            await load_courses();
        }
    }

    async can with [version, authVersion] entry {
        await check();
    }

    can with entry {
        saved: any = localStorage.getItem("sg-theme");
        prefers_dark: bool = window.matchMedia("(prefers-color-scheme: dark)").matches;
        t = str(saved) if saved else ("dark" if prefers_dark else "light");
        theme = t;
        document.documentElement.setAttribute("data-theme", t);
    }

    def toggle_theme {
        t = "dark" if theme == "light" else "light";
        theme = t;
        localStorage.setItem("sg-theme", t);
        document.documentElement.setAttribute("data-theme", t);
    }

    async def log_out {
        await sign_out();
        who = "";
        courses = [];
        navigate("/");
    }

    async def create(e: any) {
        e.preventDefault();
        name = newName.strip();
        if name == "" {
            createError = "Give the course a name.";
            return;
        }
        creating = True;
        createError = "";
        try {
            made: CourseView = await create_course(name);
            newName = "";
            courses = courses + [made];
            menuOpen = False;
            navigate("/course/" + made.id + "/notes");
        } except Exception as err {
            createError = message_of(err);
        }
        creating = False;
    }

    if not checked {
        return <div className="center-screen"><Spinner label="Opening StudyGraph…" /></div>;
    }
    if who == "" {
        return <AuthScreen onSignedIn={lambda { authVersion = authVersion + 1; }} />;
    }

    return <div className={"shell" + (" menu-open" if menuOpen else "")}>
        <header className="topbar">
            <button
                className="icon-btn menu-btn"
                aria-label="Show courses"
                onClick={lambda { menuOpen = not menuOpen; }}
            >☰</button>
            <Link to="/" className="brand"><span className="brand-mark">◆</span> StudyGraph</Link>
            <div className="topbar-right">
                <button
                    className="icon-btn"
                    aria-label="Toggle dark mode"
                    title="Toggle light or dark mode"
                    onClick={lambda { toggle_theme(); }}
                >{"☀" if theme == "dark" else "☾"}</button>
                <span className="who" title="Signed in">{who}</span>
                <button className="btn btn-ghost btn-small" onClick={log_out}>Log out</button>
            </div>
        </header>
        <div className="body">
            <aside className="sidebar">
                <div className="sidebar-title">Your courses</div>
                {<Spinner label="Loading courses…" /> if loading and len(courses) == 0 else None}
                {<ErrorBox message={error} onRetry={lambda { load_courses() }} />
                    if error != ""
                    else None}
                {<p className="muted small pad">No courses yet. Create one below.</p>
                    if not loading and error == "" and len(courses) == 0
                    else None}
                <nav className="course-list">
                    {[
                        <Link
                            key={c.id}
                            to={"/course/" + c.id + "/notes"}
                            className={"course-item" + (" active" if c.id == active else "")}
                            onClick={lambda { menuOpen = False; }}
                        >
                            <span className={"dot " + mastery_tone(c.mastery, c.concept_count)} />
                            <span className="course-name">{c.name}</span>
                            {<span className="badge" title="Concepts due for review">
                                {c.due_count}
                            </span>
                                if c.due_count > 0 and c.concept_count > 0
                                else None}
                        </Link>
                        for c in courses
                    ]}
                </nav>
                <form className="new-course" onSubmit={create}>
                    <input
                        aria-label="New course name"
                        placeholder="New course, e.g. Biology 101"
                        value={newName}
                        onInput={lambda (e: any) { newName = e.target.value; }}
                        maxLength={80}
                    />
                    <button className="btn btn-primary btn-small" type="submit" disabled={creating}>
                        {"Adding…" if creating else "Add"}
                    </button>
                </form>
                {<div className="form-error small">{createError}</div>
                    if createError != ""
                    else None}
            </aside>
            <div className="scrim" onClick={lambda { menuOpen = False; }} />
            <main className="main">{children}</main>
        </div>
    </div>;
}
