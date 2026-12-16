impl Sidebar(
    courses: list[CourseInfo],
    selected: str,
    user: str,
    theme: str,
    is_open: bool,
    on_select: Callable[[str], None],
    on_create: Callable[[str], None],
    on_theme: Callable[[], None],
    on_logout: Callable[[], None],
    creating: bool = False,
) -> JsxElement {
    has draft: str = "";
    has adding: bool = False;

    def submit(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        on_create(name);
        draft = "";
        adding = False;
    }

    return <aside className={"sidebar open" if is_open else "sidebar"}>
        <div className="brand"><div className="brand-mark">◆</div>StudyGraph</div>
        <div className="row">
            <span
                className="small muted"
                style={{"fontWeight": "600", "letterSpacing": "0.04em"}}
            >COURSES</span>
            <span className="spacer" />
            <button
                className="btn ghost sm"
                title="New course"
                onClick={lambda { adding = not adding; }}
            >＋ New</button>
        </div>
        {<form onSubmit={submit} className="stack" style={{"gap": "6px"}}>
            <input
                className="input"
                autoFocus
                placeholder="e.g. Biology 101"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            <div className="row">
                <button className="btn primary sm" type="submit" disabled={creating}>
                    {"Creating..." if creating else "Create"}
                </button>
                <button
                    className="btn ghost sm"
                    type="button"
                    onClick={lambda {
                        adding = False;
                        draft = "";
                    }}
                >Cancel</button>
            </div>
        </form>
            if adding
            else None}
        <nav className="course-list">
            {[
                <button
                    key={c.id}
                    className={"course-item on" if c.id == selected else "course-item"}
                    onClick={lambda { on_select(c.id); }}
                >
                    <span
                        className="course-dot"
                        style={{"background": ("var(--new)" if c.concepts == 0 else mastery_color(c.mastery, 1 if c.mastery > 0 else 0))}}
                    />
                    <span className="course-name">{c.name}</span>
                    {<span className="badge" title="Concepts due for review">{c.due}</span>
                        if c.due > 0
                        else None}
                </button>
                for c in courses
            ]}
        </nav>
        {<p
            className="small muted"
            style={{"padding": "0 10px"}}
        >No courses yet. Create one to get started.</p>
            if len(courses) == 0 and not adding
            else None}
        <div className="sidebar-foot stack" style={{"gap": "6px"}}>
            <button
                className="btn ghost sm"
                style={{"justifyContent": "flex-start"}}
                onClick={lambda { on_theme(); }}
            >{"☀️ Light mode" if theme == "dark" else "🌙 Dark mode"}</button>
            <div className="row">
                <span
                    className="small muted"
                    style={{"overflow": "hidden", "textOverflow": "ellipsis"}}
                >👤 {user}</span>
                <span className="spacer" />
                <button className="btn ghost sm" onClick={lambda { on_logout(); }}>Log out</button>
            </div>
        </div>
    </aside>;
}
