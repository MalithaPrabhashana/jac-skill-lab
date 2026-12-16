impl course_color(index: int) -> str {
    palette = [
        "#6366f1",
        "#14b8a6",
        "#f59e0b",
        "#ec4899",
        "#22c55e",
        "#0ea5e9",
        "#a855f7",
        "#ef4444",
    ];
    return palette[index % len(palette)];
}

impl Sidebar(
    courses: list[CourseView],
    activeId: str,
    who: str,
    theme: str,
    open: bool,
    loadError: str,
    onToggleTheme: Callable[[], None],
    onSignOut: Callable[[], None],
    onChanged: Callable[[], None],
    onClose: Callable[[], None],
) -> JsxElement {
    has draft: str = "";
    has adding: bool = False;
    has error: str = "";

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        adding = True;
        error = "";
        try {
            made = await create_course(name);
            draft = "";
            adding = False;
            onChanged();
            onClose();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            adding = False;
            error = err.detail;
        }
    }

    items = [
        <li key={c.id}>
            <Link
                to={f"/course/{c.id}/notes"}
                className={"course-link active" if c.id == activeId else "course-link"}
                onClick={lambda { onClose(); }}
            >
                <span className="course-dot" style={{"background": course_color(i)}}></span>
                <span>{c.name}</span>
                <span className="meta">{c.notes}</span>
            </Link>
        </li>
        for (i, c) in enumerate(courses)
    ];

    return <aside className={"sidebar open" if open else "sidebar"}>
        <Link
            to="/"
            className="brand"
            style={{"textDecoration": "none", "color": "inherit"}}
            onClick={lambda { onClose(); }}
        ><span className="logo">◈</span> StudyGraph
        </Link>
        <div className="side-label">Courses</div>
        <ul className="course-list">
            {items}
            {<li
                className="muted small"
                style={{"padding": "0.5rem"}}
            >No courses yet. Add your first one below.</li>
                if len(courses) == 0 and loadError == ""
                else None}
            {<li className="small" style={{"padding": "0.5rem", "color": "var(--danger)"}}>
                {loadError}
            </li>
                if loadError != ""
                else None}
        </ul>
        <form className="new-course" onSubmit={add}>
            <input
                className="input"
                placeholder="New course, e.g. Biology 101"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                aria-label="New course name"
            />
            <button
                className="btn primary"
                type="submit"
                disabled={adding or draft.strip() == ""}
                aria-label="Add course"
            >+</button>
        </form>
        {<div className="small" style={{"color": "var(--danger)"}}>{error}</div>
            if error != ""
            else None}
        <div className="side-foot">
            <span className="who">👤 {who}</span>
            <button
                className="btn ghost small"
                onClick={lambda { onToggleTheme(); }}
                title="Switch light or dark mode"
            >{"☀️" if theme == "dark" else "🌙"}</button>
            <button className="btn ghost small" onClick={lambda { onSignOut(); }}>Log out</button>
        </div>
    </aside>;
}
