impl read_hash -> list[str] {
    raw = window.location.hash;
    parts = raw.replace("#/", "").replace("#", "").split("/");
    if len(parts) >= 3 and parts[0] == "c" {
        return [parts[1], parts[2]];
    }
    return ["", "notes"];
}

impl Shell(user: str, onLogout: any) -> JsxElement {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has current: str = "";
    has tab: str = "notes";
    has draft: str = "";
    has creating: bool = False;
    has createError: str = "";
    has menuOpen: bool = False;
    has theme: str = saved_theme();
    has renaming: bool = False;
    has renameDraft: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
            wanted = read_hash();
            pick = wanted[0];
            ids = [c.id for c in got];
            if pick not in ids {
                pick = ids[0] if len(ids) > 0 else "";
            }
            current = pick;
            tab = wanted[1] if wanted[1] in [t[0] for t in TABS] else "notes";
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async def refresh {
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
        } except RemoteError as e {
            print("refresh failed", e);
        }
    }

    async can with entry {
        await load();
    }

    can with [current, tab] entry {
        if current != "" {
            window.history.replaceState(None, "", f"#/c/{current}/{tab}");
        }
    }

    async def create(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            createError = "Give the course a name, for example “Biology 101”.";
            return;
        }
        creating = True;
        createError = "";
        try {
            made: CourseInfo = await create_course(name);
            courses = courses + [made];
            current = made.id;
            tab = "notes";
            draft = "";
            menuOpen = False;
        } except RemoteError as err {
            createError = error_text(err);
        }
        creating = False;
    }

    async def remove_course(cid: str, cname: str) {
        if not window.confirm(
            f"Delete “{cname}” with all its notes, concepts, quizzes and chat? This cannot be "
            f"undone.",
        ) {
            return;
        }
        try {
            await delete_course(cid);
            left = [c for c in courses if c.id != cid];
            courses = left;
            current = left[0].id if len(left) > 0 else "";
        } except RemoteError as err {
            window.alert(error_text(err));
        }
    }

    async def save_rename(e: any) {
        e.preventDefault();
        try {
            done: CourseInfo = await rename_course(current, renameDraft);
            courses = [done if c.id == done.id else c for c in courses];
            renaming = False;
        } except RemoteError as err {
            window.alert(error_text(err));
        }
    }

    def pick_course(cid: str) {
        current = cid;
        menuOpen = False;
        renaming = False;
    }

    def toggle_theme {
        next_theme = "light" if theme == "dark" else "dark";
        apply_theme(next_theme);
        theme = next_theme;
    }

    open_course = [c for c in courses if c.id == current];
    course: CourseInfo | None = open_course[0] if len(open_course) > 0 else None;

    sidebar = <aside className={"sidebar" + (" open" if menuOpen else "")}>
        <div className="brand"><span className="brand-mark">◆</span> StudyGraph</div>
        <div className="side-label">Your courses</div>
        <nav className="course-list">
            {[
                <button
                    key={c.id}
                    className={"course-item" + (" active" if c.id == current else "")}
                    onClick={lambda { pick_course(c.id); }}
                >
                    <span
                        className="course-dot"
                        style={{"background": mastery_color(c.mastery) if c.concepts > 0 else "var(--muted-2)"}}
                    ></span>
                    <span className="course-name">{c.name}</span>
                    <span className="course-meta">{c.notes}</span>
                </button>
                for c in courses
            ]}
            {<p className="muted side-empty">No courses yet.</p>
                if len(courses) == 0 and not loading
                else None}
        </nav>
        <form className="new-course" onSubmit={create}>
            <input
                placeholder="New course, e.g. Biology 101"
                aria-label="New course name"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                maxLength={80}
            />
            <button className="btn btn-primary" type="submit" disabled={creating}>
                {"Adding…" if creating else "Add"}
            </button>
            {<div className="form-error">{createError}</div> if createError != "" else None}
        </form>
        <div className="side-foot">
            <div className="user-chip" title={user}>
                <span className="avatar">{user[:1].upper()}</span>
                <span className="user-name">{user}</span>
            </div>
            <div className="side-actions">
                <button
                    className="icon-btn"
                    onClick={toggle_theme}
                    title="Switch light / dark mode"
                    aria-label="Switch light or dark mode"
                >{"☀" if theme == "dark" else "☾"}</button>
                <button className="btn btn-ghost btn-small" onClick={onLogout}>Log out</button>
            </div>
        </div>
    </aside>;

    body: any = None;
    if loading {
        body = <div className="center-pad"><Spinner label="Loading your courses" /></div>;
    } elif error != "" {
        body = <div className="center-pad"><ErrorBox message={error} onRetry={load} /></div>;
    } elif course is None {
        body = <EmptyState
            icon="📚"
            title="Create your first course"
            text="Courses keep their own notes, concept map, quizzes and tutor chat. Add one in the sidebar, for example “Biology 101”."
        >
            <button
                className="btn btn-primary only-mobile"
                onClick={lambda { menuOpen = True; }}
            >Open courses</button>
        </EmptyState>;
    } else {
        content: any = None;
        if tab == "notes" {
            content = <NotesTab
                key={course.id}
                courseId={course.id}
                onChanged={refresh}
                onGo={lambda (t: str) { tab = t; }}
            />;
        } elif tab == "map" {
            content = <ConceptMapTab
                key={course.id}
                courseId={course.id}
                onGo={lambda (t: str) { tab = t; }}
            />;
        } elif tab == "quiz" {
            content = <QuizTab
                key={course.id}
                courseId={course.id}
                onChanged={refresh}
                onGo={lambda (t: str) { tab = t; }}
            />;
        } elif tab == "tutor" {
            content = <TutorTab
                key={course.id}
                courseId={course.id}
                onGo={lambda (t: str) { tab = t; }}
            />;
        } else {
            content = <ProgressTab
                key={course.id}
                courseId={course.id}
                onGo={lambda (t: str) { tab = t; }}
                onPickCourse={lambda (cid: str) {
                    pick_course(cid);
                    tab = "progress";
                }}
            />;
        }
        body = <div className="course-view">
            <header className="course-head">
                {<form className="rename" onSubmit={save_rename}>
                    <input
                        value={renameDraft}
                        onInput={lambda (e: any) { renameDraft = e.target.value; }}
                        maxLength={80}
                        aria-label="Course name"
                    />
                    <button className="btn btn-primary btn-small" type="submit">Save</button>
                    <button
                        className="btn btn-ghost btn-small"
                        type="button"
                        onClick={lambda { renaming = False; }}
                    >Cancel</button>
                </form>
                    if renaming
                    else <div className="title-row">
                        <h1>{course.name}</h1>
                        <span
                            className="muted head-meta"
                        >{course.notes} notes · {course.concepts} concepts{f" · "
                                f"{pct(course.mastery)} mastery"
                                if course.concepts > 0
                                else ""}</span>
                        <div className="head-actions">
                            <button
                                className="btn btn-ghost btn-small"
                                onClick={lambda {
                                    renameDraft = course.name;
                                    renaming = True;
                                }}
                            >Rename</button>
                            <button
                                className="btn btn-ghost btn-small danger"
                                onClick={lambda { remove_course(course.id, course.name) }}
                            >Delete</button>
                        </div>
                    </div>}
                <nav className="tabs" role="tablist">
                    {[
                        <button
                            key={t[0]}
                            role="tab"
                            aria-selected={tab == t[0]}
                            className={"tab" + (" on" if tab == t[0] else "")}
                            onClick={lambda { tab = t[0]; }}
                        >{t[1]}</button>
                        for t in TABS
                    ]}
                </nav>
            </header>
            <section className="tab-body">{content}</section>
        </div>;
    }

    return <div className="shell">
        <header className="topbar only-mobile">
            <button
                className="icon-btn"
                onClick={lambda { menuOpen = not menuOpen; }}
                aria-label="Open course menu"
            >☰</button>
            <span className="brand"><span className="brand-mark">◆</span> StudyGraph</span>
            <button
                className="icon-btn"
                onClick={toggle_theme}
                aria-label="Switch light or dark mode"
            >{"☀" if theme == "dark" else "☾"}</button>
        </header>
        {sidebar}
        {<div className="scrim" onClick={lambda { menuOpen = False; }}></div> if menuOpen else None}
        <main className="main">{body}</main>
    </div>;
}
