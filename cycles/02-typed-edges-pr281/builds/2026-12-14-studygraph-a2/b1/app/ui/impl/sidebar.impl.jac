impl Sidebar(
    current: str,
    user: str,
    theme: str,
    onTheme: Callable[[], None],
    onSignOut: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has adding: bool = False;
    has name: str = "";
    has addError: str = "";
    has saving: bool = False;
    has listener: Ref[any] = Ref(None);

    async def load {
        try {
            found: list[CourseInfo] = await list_courses();
            courses = found;
            error = "";
        } except Exception as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        listener.current = lambda (e: any) { asyncio.create_task(load()); };
        window.addEventListener("sg-courses", listener.current);
        await load();
    }

    can with exit {
        window.removeEventListener("sg-courses", listener.current);
    }

    async def add(e: any) {
        e.preventDefault();
        if name.strip() == "" or saving {
            return;
        }
        saving = True;
        addError = "";
        try {
            made: CourseInfo = await create_course(name);
            courses = courses + [made];
            name = "";
            adding = False;
            navigate(f"/course/{made.id}/notes");
        } except Exception as ex {
            addError = error_text(ex);
        }
        saving = False;
    }

    return <nav className="sidebar-inner" aria-label="Courses">
        <Link to="/" className="brand"><span
                className="brand-mark"
                aria-hidden="true"
            >◈</span> StudyGraph</Link>
        <div className="side-head">
            <span>Your courses</span>
            <button
                className="icon-btn"
                title="Add a course"
                aria-label="Add a course"
                onClick={lambda {
                    adding = not adding;
                    addError = "";
                }}
            >+</button>
        </div>
        {<form className="add-course" onSubmit={add}>
            <input
                autoFocus
                value={name}
                placeholder="e.g. Biology 101"
                maxLength={80}
                onInput={lambda (e: any) { name = e.target.value; }}
            />
            <div className="row">
                <button
                    className="btn btn-primary btn-small"
                    type="submit"
                    disabled={saving or name.strip() == ""}
                >{"Adding…" if saving else "Add course"}</button>
                <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    onClick={lambda {
                        adding = False;
                        name = "";
                    }}
                >Cancel</button>
            </div>
            {<div className="form-error">{addError}</div> if addError != "" else None}
        </form>
            if adding
            else None}
        <div className="course-list">
            {<Spinner label="Loading courses…" /> if loading else None}
            {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
            {<p className="side-empty">No courses yet. Add one to start uploading notes.</p>
                if not loading and error == "" and len(courses) == 0
                else None}
            {[
                <Link
                    key={c.id}
                    to={f"/course/{c.id}/notes"}
                    className={"course-link" + (" active" if c.id == current else "")}
                >
                    <span className="course-dot" aria-hidden="true">{c.name[:1].upper()}</span>
                    <span className="course-name">{c.name}</span>
                    <span className="course-count" title="Notes">{c.notes}</span>
                </Link>
                for c in courses
            ]}
        </div>
        <div className="side-foot">
            <button
                className="btn btn-ghost btn-small"
                onClick={onTheme}
                title="Switch light or dark mode"
            >{"☀ Light mode" if theme == "dark" else "☾ Dark mode"}</button>
            <div className="user-row">
                <span className="user-name" title={user}>{user}</span>
                <button className="btn btn-ghost btn-small" onClick={onSignOut}>Log out</button>
            </div>
        </div>
    </nav>;
}
