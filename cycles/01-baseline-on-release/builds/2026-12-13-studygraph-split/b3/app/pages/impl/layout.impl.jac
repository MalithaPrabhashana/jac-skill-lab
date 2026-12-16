impl layout -> JsxLayout {
    has phase: str = "loading";
    has who: str = "";
    has courses: list[CourseInfo] = [];
    has courses_error: str = "";
    has courses_loading: bool = False;
    has theme: str = "light";
    has menu_open: bool = False;
    has new_name: str = "";
    has creating: bool = False;
    has create_error: str = "";
    has tick: int = 0;
    has listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path: str = loc.pathname;
    parts = path.split("/");
    active_id = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    async def load_courses {
        courses_loading = True;
        courses_error = "";
        try {
            courses = await list_courses();
        } except RemoteError as e {
            courses_error = e.detail;
        }
        courses_loading = False;
    }

    async def check_session {
        if await signed_in() {
            who = await signed_in_name();
            phase = "in";
        } else {
            phase = "out";
        }
    }

    async can with entry {
        theme = document.documentElement.getAttribute("data-theme") or "light";
        listener.current = lambda (e: any) { tick = tick + 1; };
        window.addEventListener("sg-courses", listener.current);
        await check_session();
    }

    can with exit {
        window.removeEventListener("sg-courses", listener.current);
    }

    async can with [phase, tick] entry {
        if phase == "in" {
            await load_courses();
        }
    }

    can with [path] entry {
        menu_open = False;
    }

    def toggle_theme {
        nxt = "light" if theme == "dark" else "dark";
        document.documentElement.setAttribute("data-theme", nxt);
        localStorage.setItem("sg_theme", nxt);
        theme = nxt;
    }

    async def logout {
        await sign_out();
        courses = [];
        who = "";
        phase = "out";
        navigate("/");
    }

    async def create(e: any) {
        e.preventDefault();
        name = new_name.strip();
        if name == "" {
            return;
        }
        creating = True;
        create_error = "";
        try {
            made = await create_course(name);
            new_name = "";
            creating = False;
            await load_courses();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            creating = False;
            create_error = err.detail;
        }
    }

    if phase == "loading" {
        return <div className="auth-wrap"><span className="spinner"></span></div>;
    }
    if phase == "out" {
        return <AuthScreen done={check_session} />;
    }

    return <div className="shell">
        <div
            className={"scrim open" if menu_open else "scrim"}
            onClick={lambda { menu_open = False; }}
        ></div>
        <aside className={"sidebar open" if menu_open else "sidebar"}>
            <Link to="/" className="brand">
                <div className="brand-mark">SG</div>
                <span style={{"color": "var(--text)"}}>StudyGraph</span>
            </Link>
            <div className="side-label" style={{"padding": "6px 20px"}}>Courses</div>
            <div className="course-list">
                {<div className="loading small"><span
                        className="spinner"
                    ></span>Loading courses...</div>
                    if courses_loading and len(courses) == 0
                    else None}
                {<div className="small" style={{"padding": "0 8px"}}>
                    <p className="muted">{courses_error}</p>
                    <button className="btn small" onClick={load_courses}>Retry</button>
                </div>
                    if courses_error != ""
                    else None}
                {<p
                    className="muted small"
                    style={{"padding": "0 8px"}}
                >No courses yet. Create one below.</p>
                    if not courses_loading and courses_error == "" and len(courses) == 0
                    else None}
                {[
                    <Link
                        key={c.id}
                        to={f"/course/{c.id}/notes"}
                        className={"course-link active" if c.id == active_id else "course-link"}
                    >
                        <span
                            style={{"overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}
                        >{c.name}</span>
                        <span className="count">{c.note_count}</span>
                    </Link>
                    for c in courses
                ]}
            </div>
            <form className="side-section stack" style={{"gap": "6px"}} onSubmit={create}>
                <div className="row" style={{"flexWrap": "nowrap", "gap": "6px"}}>
                    <input
                        className="input"
                        placeholder="New course, e.g. Biology 101"
                        value={new_name}
                        aria-label="New course name"
                        onInput={lambda (e: any) { new_name = e.target.value; }}
                    />
                    <button
                        className="btn primary"
                        type="submit"
                        disabled={creating or new_name.strip() == ""}
                        aria-label="Create course"
                    >+</button>
                </div>
                {<p className="small" style={{"color": "var(--danger)", "margin": "0"}}>
                    {create_error}
                </p>
                    if create_error != ""
                    else None}
            </form>
            <div className="side-footer">
                <div className="user-chip">
                    <div className="avatar">{who[:1].upper() if who != "" else "?"}</div>
                    <span
                        className="small"
                        style={{"overflow": "hidden", "textOverflow": "ellipsis"}}
                    >{who}</span>
                </div>
                <div className="row" style={{"gap": "4px", "flexWrap": "nowrap"}}>
                    <button
                        className="btn ghost small"
                        onClick={toggle_theme}
                        title="Toggle light and dark mode"
                        aria-label="Toggle theme"
                    >{"☀️" if theme == "dark" else "🌙"}</button>
                    <button className="btn ghost small" onClick={logout}>Log out</button>
                </div>
            </div>
        </aside>
        <div className="main">
            <div className="topbar">
                <button
                    className="btn ghost small"
                    onClick={lambda { menu_open = True; }}
                    aria-label="Open menu"
                >☰</button>
                <strong>StudyGraph</strong>
            </div>
            <div className="content"><Outlet /></div>
        </div>
    </div>;
}
