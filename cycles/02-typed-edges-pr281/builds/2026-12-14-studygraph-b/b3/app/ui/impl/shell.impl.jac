impl Shell(courseId: str, tab: str) -> JsxElement {
    has who: str = "";
    has checked: bool = False;
    has courses: list[CourseInfo] = [];
    has loaded: bool = False;
    has error: str = "";
    has drawer: bool = False;
    has adding: bool = False;
    has draft: str = "";
    has creating: bool = False;
    has theme: str = initial_theme();
    has bump: int = 0;
    has renaming: bool = False;
    has rename_draft: str = "";
    has menu: bool = False;

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("sg-theme", theme);
    }

    async def check {
        name: str = await signed_in_as();
        who = name;
        checked = True;
    }

    async can with entry {
        await check();
    }

    async def load {
        error = "";
        try {
            found: list[CourseInfo] = await list_courses();
            courses = found;
            loaded = True;
            if courseId == "" and len(found) > 0 {
                navigate("/course/" + found[0].id + "/notes");
            }
        } except RemoteError as err {
            error = error_text(err);
            loaded = True;
        }
    }

    async can with [who, bump] entry {
        if who != "" {
            await load();
        }
    }

    async def add_course(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        creating = True;
        try {
            made: CourseInfo = await create_course(name);
            draft = "";
            adding = False;
            creating = False;
            drawer = False;
            courses = courses + [made];
            navigate("/course/" + made.id + "/notes");
        } except RemoteError as err {
            creating = False;
            error = error_text(err);
        }
    }

    async def save_rename(e: any) {
        e.preventDefault();
        name = rename_draft.strip();
        renaming = False;
        if name == "" {
            return;
        }
        try {
            updated: CourseInfo = await rename_course(courseId, name);
            courses = [updated if c.id == updated.id else c for c in courses];
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def remove_course {
        menu = False;
        if not window.confirm(
            "Delete this course with all its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(courseId);
            rest = [c for c in courses if c.id != courseId];
            courses = rest;
            if rest {
                navigate("/course/" + rest[0].id + "/notes");
            } else {
                navigate("/");
            }
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def leave {
        await sign_out();
        who = "";
        courses = [];
        loaded = False;
        navigate("/");
    }

    def go(cid: str, t: str) {
        drawer = False;
        navigate("/course/" + cid + "/" + t);
    }

    def changed {
        bump = bump + 1;
    }

    if not checked {
        return <Spinner label="Loading StudyGraph…" center={True} />;
    }
    if who == "" {
        return <AuthScreen onDone={check} />;
    }

    current: CourseInfo | None = None;
    for c in courses {
        if c.id == courseId {
            current = c;
        }
    }

    sidebar = <aside className={"sidebar" + (" open" if drawer else "")}>
        <div className="brand"><div className="brand-mark">◆</div>StudyGraph</div>
        <div className="side-section">Courses<span className="spacer" /><button
                className="btn ghost sm"
                title="New course"
                onClick={lambda { adding = not adding; }}
            >＋ New</button></div>
        {<form className="new-course stack" onSubmit={add_course}>
            <input
                className="input"
                autoFocus={True}
                placeholder="e.g. Biology 101"
                value={draft}
                maxLength={80}
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            <div className="row">
                <button
                    className="btn primary sm"
                    type="submit"
                    disabled={creating or draft.strip() == ""}
                >{"Creating…" if creating else "Create course"}</button>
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
                    className={"course-item" + (" active" if c.id == courseId else "")}
                    onClick={lambda { go(c.id, tab if courseId != "" else "notes"); }}
                >
                    <div className="name">{c.name}</div>
                    <div className="meta">
                        <span>{str(c.concepts) + " concepts"}</span>
                        <div className="mini-bar">
                            <span
                                style={{"width": pct(c.mastery), "background": level_color(level_of(c.mastery))}}
                            />
                        </div>
                        <span>{pct(c.mastery)}</span>
                    </div>
                </button>
                for c in courses
            ]}
            {<div className="muted small" style={{"padding": "8px 12px"}}>No courses yet.</div>
                if loaded and not courses
                else None}
        </nav>
        <div className="side-foot">
            <div className="avatar">{who[:1]}</div>
            <div
                className="spacer small"
                style={{"overflow": "hidden", "textOverflow": "ellipsis"}}
            >{who}</div>
            <button
                className="btn ghost icon"
                title={"Switch to light mode" if theme == "dark" else "Switch to dark mode"}
                onClick={lambda { theme = "light" if theme == "dark" else "dark"; }}
            >{"☀️" if theme == "dark" else "🌙"}</button>
            <button className="btn ghost sm" onClick={leave}>Log out</button>
        </div>
    </aside>;

    body: JsxElement = <div className="content">
        <Spinner label="Loading your courses…" center={True} />
    </div>;
    if error != "" and not courses {
        body = <div className="content">
            <ErrorBox message={error} onRetry={load} title="Could not load your courses" />
        </div>;
    } elif loaded and not courses {
        body = <div className="content">
            <Empty
                icon="📚"
                title="Create your first course"
                text="A course holds its own notes, concept map, quizzes and tutor chat. Start with one class you are studying."
            >
                <button
                    className="btn primary"
                    onClick={lambda {
                        adding = True;
                        drawer = True;
                    }}
                >＋ New course</button>
            </Empty>
        </div>;
    } elif loaded and current is None and courseId != "" {
        body = <div className="content">
            <Empty
                icon="🔍"
                title="Course not found"
                text="This course does not exist or belongs to someone else."
            >
                <button
                    className="btn"
                    onClick={lambda { navigate("/"); }}
                >Go to my courses</button>
            </Empty>
        </div>;
    } elif current is not None {
        panel: JsxElement = <NotesTab courseId={courseId} onChanged={changed} />;
        flush = False;
        if tab == "map" {
            panel = <MapTab courseId={courseId} onChanged={changed} />;
            flush = True;
        } elif tab == "quiz" {
            panel = <QuizTab courseId={courseId} onChanged={changed} />;
        } elif tab == "tutor" {
            panel = <TutorTab courseId={courseId} />;
            flush = True;
        } elif tab == "progress" {
            panel = <ProgressTab courseId={courseId} />;
        }
        body = <>
            <div className="topbar">
                <button
                    className="btn ghost icon menu-btn"
                    title="Courses"
                    onClick={lambda { drawer = True; }}
                >☰</button>
                {<form className="row" style={{"flex": "1"}} onSubmit={save_rename}>
                    <input
                        className="input"
                        autoFocus={True}
                        value={rename_draft}
                        maxLength={80}
                        onInput={lambda (e: any) { rename_draft = e.target.value; }}
                    />
                    <button className="btn primary sm" type="submit">Save</button>
                    <button
                        className="btn ghost sm"
                        type="button"
                        onClick={lambda { renaming = False; }}
                    >Cancel</button>
                </form>
                    if renaming
                    else <h1>{current.name}</h1>}
                <span className="spacer" />
                {<span className="badge accent">
                    {str(current.notes) + " notes · " + str(current.concepts) + " concepts"}
                </span>
                    if not renaming
                    else None}
                <div style={{"position": "relative"}}>
                    <button
                        className="btn ghost icon"
                        title="Course options"
                        onClick={lambda { menu = not menu; }}
                    >⋯</button>
                    {<div
                        className="card"
                        style={{"position": "absolute", "right": "0", "top": "40px", "zIndex": "20", "padding": "6px", "minWidth": "170px"}}
                    >
                        <button
                            className="btn ghost sm"
                            style={{"width": "100%", "justifyContent": "flex-start"}}
                            onClick={lambda {
                                menu = False;
                                renaming = True;
                                rename_draft = current.name if current is not None else "";
                            }}
                        >✏️ Rename course</button>
                        <button
                            className="btn ghost sm danger"
                            style={{"width": "100%", "justifyContent": "flex-start"}}
                            onClick={remove_course}
                        >🗑️ Delete course</button>
                    </div>
                        if menu
                        else None}
                </div>
            </div>
            <nav className="tabs">
                {[
                    <button
                        key={t[0]}
                        className={"tab" + (" active" if t[0] == tab else "")}
                        onClick={lambda { go(courseId, t[0]); }}
                    ><span className="tab-icon">{t[2]}</span>{t[1]}</button>
                    for t in TABS
                ]}
            </nav>
            {<div className="content" style={{"flex": "0 0 auto", "paddingBottom": "0"}}>
                <ErrorBox message={error} onRetry={load} />
            </div>
                if error != ""
                else None}
            <div className={"content" + (" flush" if flush else "")}>{panel}</div>
        </>;
    }

    return <div className="layout">
        {sidebar}
        <div
            className={"scrim" + (" show" if drawer else "")}
            onClick={lambda { drawer = False; }}
        />
        <main className="main">
            {body
                if courseId != "" or not loaded or not courses or error != ""
                else <div className="content">
                    <Spinner label="Opening your course…" center={True} />
                </div>}
        </main>
    </div>;
}
