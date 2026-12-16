impl course_color(i: int) -> str {
    return COURSE_COLORS[i % len(COURSE_COLORS)];
}

impl Sidebar(
    courses: list[CourseInfo],
    current: str,
    user: str,
    dark: bool,
    open: bool,
    loading: bool,
    onToggleTheme: any,
    onLogout: any,
    onClose: any,
) -> JsxElement {
    has adding: bool = False;
    has draft: str = "";
    has busy: bool = False;
    has error: str = "";

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        busy = True;
        error = "";
        try {
            made = await create_course(name);
            draft = "";
            adding = False;
            notify_courses();
            navigate("/course/" + made.id + "/notes");
            onClose();
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    return <>
        <div className={"scrim open" if open else "scrim"} onClick={onClose} />
        <aside className={"sidebar open" if open else "sidebar"}>
            <Link
                to="/"
                className="brand"
                style={{"color": "var(--text)", "textDecoration": "none"}}
                onClick={onClose}
            ><span className="brand-mark">◆</span><span>StudyGraph</span></Link>
            <div className="side-section">
                <Link
                    to="/"
                    className={"course-link active" if current == "home" else "course-link"}
                    onClick={onClose}
                ><span>🏠</span><span className="course-name">Overview</span></Link>
            </div>
            <div className="side-label row between" style={{"paddingRight": "14px"}}>
                <span>Courses</span>
                <button
                    className="btn ghost small icon"
                    title="New course"
                    aria-label="New course"
                    onClick={lambda {
                        adding = not adding;
                        error = "";
                    }}
                >＋</button>
            </div>
            <div className="side-grow">
                <div className="side-section">
                    {<form className="new-course" onSubmit={add}>
                        <input
                            className="input"
                            autoFocus
                            placeholder="e.g. Biology 101"
                            value={draft}
                            onInput={lambda (e: any) { draft = e.target.value; }}
                        />
                        <button
                            className="btn primary small"
                            type="submit"
                            disabled={busy or draft.strip() == ""}
                        >Add</button>
                    </form>
                        if adding
                        else None}
                    {<div className="small" style={{"color": "var(--red)", "padding": "0 6px 6px"}}>
                        {error}
                    </div>
                        if error != ""
                        else None}
                    {<div style={{"padding": "8px"}}>
                        <div className="skeleton" />
                        <div className="skeleton" style={{"marginTop": "10px", "width": "70%"}} />
                    </div>
                        if loading
                        else None}
                    {<p
                        className="small faint"
                        style={{"padding": "6px 8px"}}
                    >No courses yet. Press ＋ to add one.</p>
                        if not loading and len(courses) == 0 and not adding
                        else None}
                    <ul className="course-list">
                        {[
                            <li key={c.id}>
                                <Link
                                    to={"/course/" + c.id + "/notes"}
                                    className={"course-link active" if c.id == current else "course-link"}
                                    onClick={onClose}
                                >
                                    <span
                                        className="course-dot"
                                        style={{"background": course_color(i)}}
                                    />
                                    <span className="course-name">{c.name}</span>
                                    {<span className="badge accent" title="Concepts due for review">
                                        {c.due_count}
                                    </span>
                                        if c.due_count > 0
                                        else None}
                                </Link>
                            </li>
                            for (i, c) in enumerate(courses)
                        ]}
                    </ul>
                </div>
            </div>
            <div className="side-foot">
                <span className="side-user" title={user}>👤 {user}</span>
                <button
                    className="btn ghost icon theme-toggle"
                    title="Toggle dark mode"
                    aria-label="Toggle dark mode"
                    onClick={onToggleTheme}
                >{"☀️" if dark else "🌙"}</button>
                <button className="btn small" onClick={onLogout}>Log out</button>
            </div>
        </aside>
    </>;
}
