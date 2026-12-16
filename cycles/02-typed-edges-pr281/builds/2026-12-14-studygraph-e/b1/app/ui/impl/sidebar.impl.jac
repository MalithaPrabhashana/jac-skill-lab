impl Sidebar(
    courses: list[CourseView],
    activeId: str,
    user: str,
    theme: str,
    isOpen: bool,
    onToggleTheme: Callable[[], None],
    onSignOut: any,
    onClose: Callable[[], None],
    onChanged: Callable[[], None],
) -> JsxElement {
    has adding: bool = False;
    has draft: str = "";
    has busy: bool = False;
    has problem: str = "";

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        busy = True;
        problem = "";
        try {
            made: CourseView = await create_course(name);
            draft = "";
            adding = False;
            onChanged();
            onClose();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            problem = error_text(err);
        }
        busy = False;
    }

    return <aside className={"sidebar open" if isOpen else "sidebar"}>
        <Link to="/" className="brand" onClick={lambda { onClose(); }}><span
                className="brand-mark"
            >◆</span>StudyGraph</Link>
        <div className="side-section">
            <span>Courses</span>
            <span className="spacer"></span>
            <button
                className="btn ghost small"
                title="New course"
                onClick={lambda {
                    adding = not adding;
                    problem = "";
                }}
            >＋ New</button>
        </div>
        {<form className="stack" style={{"padding": "0 0.8rem 0.6rem"}} onSubmit={add}>
            <input
                className="input"
                autoFocus={True}
                placeholder="e.g. Biology 101"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            {<div className="small" style={{"color": "var(--danger)"}}>{problem}</div>
                if problem != ""
                else None}
            <div className="row">
                <button
                    className="btn primary small"
                    type="submit"
                    disabled={busy or draft.strip() == ""}
                >Create course</button>
                <button
                    className="btn ghost small"
                    type="button"
                    onClick={lambda { adding = False; }}
                >Cancel</button>
            </div>
        </form>
            if adding
            else None}
        <nav className="course-list">
            {[
                <Link
                    key={c.id}
                    to={f"/course/{c.id}/notes"}
                    className={"course-link active" if c.id == activeId else "course-link"}
                    onClick={lambda { onClose(); }}
                >
                    <span
                        className="course-dot"
                        style={{"background": band_color(mastery_band(c.mastery, 1 if c.mastery > 0.0 else 0))}}
                    ></span>
                    <span className="name">{c.name}</span>
                    {<span className="badge info" title="Concepts due for review">
                        {c.due_count}
                    </span>
                        if c.due_count > 0
                        else None}
                </Link>
                for c in courses
            ]}
            {<p
                className="small muted"
                style={{"padding": "0.4rem 0.7rem"}}
            >No courses yet. Create one to get started.</p>
                if len(courses) == 0
                else None}
        </nav>
        <div className="side-foot">
            <span className="avatar">{user[0:1]}</span>
            <span
                className="small"
                style={{"flex": "1", "overflow": "hidden", "textOverflow": "ellipsis"}}
            >{user}</span>
            <button
                className="btn ghost small"
                title="Switch light or dark mode"
                onClick={lambda { onToggleTheme(); }}
            >{"☾" if theme == "light" else "☀"}</button>
            <button className="btn ghost small" onClick={onSignOut}>Log out</button>
        </div>
    </aside>;
}
