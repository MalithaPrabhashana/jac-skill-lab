impl ThemeToggle -> JsxElement {
    has theme: str = "";

    can with entry {
        saved = localStorage.getItem("sg_theme");
        start = "dark" if saved == "dark" else "light";
        if saved is None or saved == "" {
            if window.matchMedia("(prefers-color-scheme: dark)").matches {
                start = "dark";
            }
        }
        document.documentElement.setAttribute("data-theme", start);
        theme = start;
    }

    def flip {
        nxt = "light" if theme == "dark" else "dark";
        document.documentElement.setAttribute("data-theme", nxt);
        localStorage.setItem("sg_theme", nxt);
        theme = nxt;
    }

    return <button
        className="icon-btn"
        title="Switch light or dark mode"
        aria-label="Switch light or dark mode"
        onClick={flip}
    >{"☀" if theme == "dark" else "☾"}</button>;
}

impl Sidebar(current: str, user: str, refresh: int, onSignOut: any, onPick: any) -> JsxElement {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has adding: bool = False;
    has draft: str = "";
    has saving: bool = False;
    has addError: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            found: list[CourseView] = await list_courses();
            courses = found;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [refresh] entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            addError = "Give the course a name.";
            return;
        }
        saving = True;
        addError = "";
        try {
            made: CourseView = await create_course(name);
            draft = "";
            adding = False;
            courses = courses + [made];
            onPick();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            addError = error_text(err);
        }
        saving = False;
    }

    return <nav className="sidebar-inner" aria-label="Courses">
        <div className="side-head">
            <Link to="/" className="brand" onClick={lambda { onPick(); }}>
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </Link>
            <ThemeToggle />
        </div>
        <div className="side-section">
            <div className="side-label">Courses</div>
            {<Spinner label="Loading courses" /> if loading and len(courses) == 0 else None}
            {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
            {<p className="side-empty">No courses yet. Create one to start.</p>
                if not loading and error == "" and len(courses) == 0
                else None}
            <ul className="course-list">
                {[
                    <li key={c.id}>
                        <Link
                            to={f"/course/{c.id}/notes"}
                            className={"course-link" + (" active" if c.id == current else "")}
                            onClick={lambda { onPick(); }}
                        >
                            <span
                                className="dot"
                                style={{"background": mastery_color(c.mastery) if c.concept_count > 0 else "var(--muted-2)"}}
                            />
                            <span className="course-name">{c.name}</span>
                            {<span className="badge" title="Concepts due for review">
                                {c.due_count}
                            </span>
                                if c.due_count > 0 and c.concept_count > 0
                                else None}
                        </Link>
                    </li>
                    for c in courses
                ]}
            </ul>
            {(<form className="add-course" onSubmit={add}>
                <input
                    autoFocus
                    value={draft}
                    placeholder="e.g. Biology 101"
                    aria-label="Course name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                {<div className="form-error">{addError}</div> if addError != "" else None}
                <div className="row-gap">
                    <button className="btn btn-primary btn-small" type="submit" disabled={saving}>
                        {"Creating..." if saving else "Create"}
                    </button>
                    <button
                        className="btn btn-small btn-ghost"
                        type="button"
                        onClick={lambda {
                            adding = False;
                            addError = "";
                        }}
                    >Cancel</button>
                </div>
            </form>)
                if adding
                else <button
                    className="btn btn-ghost btn-block new-course"
                    onClick={lambda { adding = True; }}
                >+ New course</button>}
        </div>
        <div className="side-foot">
            <span className="user-chip" title="Signed in">{user[:1].upper()}</span>
            <span className="user-name">{user}</span>
            <button className="btn btn-small btn-ghost" onClick={onSignOut}>Log out</button>
        </div>
    </nav>;
}
