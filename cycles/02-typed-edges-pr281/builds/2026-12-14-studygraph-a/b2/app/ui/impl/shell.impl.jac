impl Shell(activeId: str, activeTab: str, children: any) -> JsxElement {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has adding: bool = False;
    has draft: str = "";
    has saving: bool = False;
    has who: str = "";
    has theme: str = "light";
    has menuOpen: bool = False;
    has renaming: bool = False;
    has renameDraft: str = "";

    async def load {
        error = "";
        try {
            courses = await list_courses();
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    can with entry {
        kept = current_theme();
        theme = kept;
        apply_theme(kept);
    }

    async can with entry {
        who = await signed_in_name();
    }

    async can with [activeId, activeTab] entry {
        menuOpen = False;
        if activeId != "" {
            localStorage.setItem("studygraph-last-course", activeId);
        }
        await load();
    }

    has listener: Ref[any] = Ref(None);

    can with entry {
        listener.current = lambda { load() };
        window.addEventListener("studygraph:changed", listener.current);
    }

    can with exit {
        window.removeEventListener("studygraph:changed", listener.current);
    }

    def toggle_theme {
        flipped = "light" if theme == "dark" else "dark";
        theme = flipped;
        apply_theme(flipped);
    }

    async def add_course(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        saving = True;
        error = "";
        try {
            made: CourseInfo = await create_course(name);
            draft = "";
            adding = False;
            courses = courses + [made];
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            error = error_text(err);
        }
        saving = False;
    }

    async def save_rename(e: any) {
        e.preventDefault();
        try {
            changed: CourseInfo = await rename_course(activeId, renameDraft);
            courses = [changed if c.id == changed.id else c for c in courses];
            renaming = False;
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def remove_course {
        if not window.confirm(
            "Delete this course with all its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(activeId);
            localStorage.removeItem("studygraph-last-course");
            navigate("/");
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def leave {
        await sign_out();
        localStorage.removeItem("studygraph-last-course");
        window.location.assign("/");
    }

    active = [c for c in courses if c.id == activeId];
    current: CourseInfo | None = active[0] if len(active) > 0 else None;

    return <div className={"shell" + (" menu-open" if menuOpen else "")}>
        <aside className="sidebar">
            <div className="sidebar-top">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                    >◆</span> StudyGraph</Link>
                <button
                    className="icon-btn sidebar-close"
                    aria-label="Close menu"
                    onClick={lambda { menuOpen = False; }}
                >✕</button>
            </div>
            <div className="sidebar-section-title">
                <span>Courses</span>
                <button
                    className="icon-btn"
                    aria-label="New course"
                    title="New course"
                    onClick={lambda { adding = not adding; }}
                >+</button>
            </div>
            {<form className="new-course" onSubmit={add_course}>
                <input
                    autoFocus
                    value={draft}
                    maxLength={120}
                    placeholder="e.g. Biology 101"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <div className="row gap-s">
                    <button className="btn btn-primary btn-small" type="submit" disabled={saving}>
                        {"Adding..." if saving else "Add course"}
                    </button>
                    <button
                        className="btn btn-ghost btn-small"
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
                {<div className="sidebar-loading"><Spinner label="Loading courses" /></div>
                    if loading
                    else None}
                {<p className="sidebar-empty">No courses yet. Add one to get started.</p>
                    if not loading and len(courses) == 0 and not adding
                    else None}
                {[
                    <Link
                        key={c.id}
                        to={f"/course/{c.id}/{activeTab if activeTab != '' else 'notes'}"}
                        className={"course-link" + (" active" if c.id == activeId else "")}
                    >
                        <span className="course-dot" aria-hidden="true">{c.name[0:1].upper()}</span>
                        <span className="course-name">{c.name}</span>
                        <span className="course-count" title="Notes">{c.notes}</span>
                    </Link>
                    for c in courses
                ]}
            </nav>
            <div className="sidebar-bottom">
                <button className="btn btn-ghost btn-small" onClick={toggle_theme}>
                    {"☀ Light mode" if theme == "dark" else "☾ Dark mode"}
                </button>
                <div className="who">
                    <span className="avatar" aria-hidden="true">{who[0:1].upper()}</span>
                    <span className="who-name">{who}</span>
                    <button className="btn btn-ghost btn-small" onClick={leave}>Log out</button>
                </div>
            </div>
        </aside>
        <div className="scrim" onClick={lambda { menuOpen = False; }}></div>
        <main className="main">
            <header className="topbar">
                <button
                    className="icon-btn menu-btn"
                    aria-label="Open menu"
                    onClick={lambda { menuOpen = True; }}
                >☰</button>
                {<div className="course-title">
                    {<form className="rename-form" onSubmit={save_rename}>
                        <input
                            autoFocus
                            value={renameDraft}
                            maxLength={120}
                            onInput={lambda (e: any) { renameDraft = e.target.value; }}
                        />
                        <button className="btn btn-primary btn-small" type="submit">Save</button>
                        <button
                            className="btn btn-ghost btn-small"
                            type="button"
                            onClick={lambda { renaming = False; }}
                        >Cancel</button>
                    </form>
                        if renaming
                        else <h1>{current.name}</h1>}
                    {<div className="course-actions">
                        <button
                            className="btn btn-ghost btn-small"
                            onClick={lambda {
                                renameDraft = current.name;
                                renaming = True;
                            }}
                        >Rename</button>
                        <button
                            className="btn btn-ghost btn-small danger"
                            onClick={remove_course}
                        >Delete</button>
                    </div>
                        if not renaming
                        else None}
                </div>
                    if current is not None
                    else <h1 className="course-title">
                        {"Your courses" if activeId == "" else ""}
                    </h1>}
            </header>
            <ErrorBox message={error} onRetry={load} />
            {<nav className="tabs" role="tablist">
                {[
                    <Link
                        key={t[0]}
                        role="tab"
                        to={f"/course/{activeId}/{t[0]}"}
                        className={"tab" + (" active" if t[0] == activeTab else "")}
                    >{t[1]}</Link>
                    for t in TABS
                ]}
            </nav>
                if current is not None
                else None}
            <section className="content">{children}</section>
        </main>
    </div>;
}
