impl NewCourseForm(onMade: any = None, autoFocus: bool = False) -> JsxElement {
    has draft: str = "";
    has error: str = "";
    has busy: bool = False;

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            error = "Give the course a name, such as Biology 101.";
            return;
        }
        busy = True;
        try {
            made: CourseInfo = await add_course(name);
            draft = "";
            error = "";
            busy = False;
            if onMade {
                await onMade(made);
            }
            navigate("/course/" + made.id + "/notes");
        } except RemoteError as ex {
            error = ex.detail;
            busy = False;
        }
    }

    return <form onSubmit={add} className="stack">
        <div className="row">
            <input
                className="input"
                value={draft}
                autoFocus={autoFocus}
                maxLength={80}
                placeholder="Course name, e.g. Biology 101"
                onInput={lambda (e: any) { draft = e.target.value; }}
                aria-label="Course name"
            />
            <button className="btn primary" type="submit" disabled={busy}>Create</button>
        </div>
        {<div className="small" style={{"color": "var(--danger)"}}>{error}</div>
            if error != ""
            else None}
    </form>;
}

impl Shell(current: str, children: any, refresh: int = 0) -> JsxElement {
    has courses: list[CourseInfo] = [];
    has who: str = "";
    has open: bool = False;
    has adding: bool = False;
    has error: str = "";
    has loaded: bool = False;

    async def load {
        me = await signed_in_as();
        if me == "" {
            navigate("/");
            return;
        }
        who = me;
        try {
            cs: list[CourseInfo] = await list_courses();
            courses = cs;
            error = "";
        } except RemoteError as ex {
            error = ex.detail;
        }
        loaded = True;
    }

    async can with [current, refresh] entry {
        open = False;
        await load();
    }

    async def logout {
        await sign_out();
        localStorage.removeItem("sg_last");
        window.location.assign("/");
    }

    async def made(c: CourseInfo) {
        adding = False;
        courses = courses + [c];
    }

    return <div className={"shell" + (" open" if open else "")}>
        <div className="scrim" onClick={lambda { open = False; }}></div>
        <aside className="sidebar" aria-label="Courses">
            <Link to="/" className="brand"><span className="brand-mark">SG</span>StudyGraph</Link>
            <div className="row">
                <span className="side-title">Courses</span>
                <span className="spacer"></span>
                <button
                    className="btn ghost small"
                    onClick={lambda { adding = not adding; }}
                    aria-label="New course"
                >{"✕" if adding else "+ New"}</button>
            </div>
            {<NewCourseForm onMade={made} autoFocus={True} /> if adding else None}
            {<div className="small" style={{"color": "var(--danger)"}}>{error}</div>
                if error != ""
                else None}
            {<Spinner label="Loading courses" /> if not loaded else None}
            {<p
                className="muted small"
                style={{"padding": "0 0.5rem"}}
            >No courses yet. Create one to start uploading notes.</p>
                if loaded and len(courses) == 0 and not adding
                else None}
            <ul className="course-list">
                {[
                    <li key={c.id}>
                        <Link
                            to={"/course/" + c.id + "/notes"}
                            className={"on" if c.id == current else ""}
                        >
                            <span
                                className="course-dot"
                                style={{"background": level_color(mastery_level(c.mastery, 1 if c.mastery > 0 else 0))}}
                            ></span>
                            <span className="course-name">{c.name}</span>
                            <span className="course-meta">
                                {str(c.concepts) + " concepts" if c.concepts > 0 else ""}
                            </span>
                        </Link>
                    </li>
                    for c in courses
                ]}
            </ul>
            <div className="side-foot">
                <ThemeToggle />
                <div className="who">Signed in as <b>{who}</b></div>
                <button className="btn small" onClick={logout}>Log out</button>
            </div>
        </aside>
        <div>
            <div className="topbar">
                <button
                    className="btn ghost small"
                    onClick={lambda { open = True; }}
                    aria-label="Open menu"
                >☰</button>
                <span className="brand"><span className="brand-mark">SG</span>StudyGraph</span>
            </div>
            <main className="main">{children}</main>
        </div>
    </div>;
}
