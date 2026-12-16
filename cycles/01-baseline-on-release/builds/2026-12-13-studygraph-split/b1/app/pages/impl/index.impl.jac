impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has streak: StreakInfo | None = None;
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has busy: bool = False;
    has create_error: str = "";
    has listener: Ref[any] = Ref(None);

    async def load {
        try {
            courses = await list_courses();
            streak = await study_streak();
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        listener.current = lambda (e: any) { asyncio.create_task(load()); };
        window.addEventListener("sg:courses", listener.current);
        await load();
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    async def create(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        busy = True;
        create_error = "";
        try {
            made = await create_course(name);
            draft = "";
            notify_courses();
            navigate("/course/" + made.id + "/notes");
        } except RemoteError as err {
            create_error = err.detail;
        }
        busy = False;
    }

    form = <form
        className="row"
        onSubmit={create}
        style={{"maxWidth": "460px", "margin": "0 auto"}}
    >
        <input
            className="input"
            style={{"flex": "1"}}
            placeholder="Course name, e.g. Biology 101"
            value={draft}
            onInput={lambda (e: any) { draft = e.target.value; }}
        />
        <button className="btn primary" type="submit" disabled={busy or draft.strip() == ""}>
            {"Creating…" if busy else "Create course"}
        </button>
    </form>;

    if loading {
        return <Spinner label="Loading your courses…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} title="Couldn't load your courses" />;
    }
    if len(courses) == 0 {
        return <div>
            <h1>Welcome to StudyGraph 👋</h1>
            <p
                className="muted"
            >Create a course, upload your lecture notes, and StudyGraph will build a concept map, quiz you on your weak spots and answer questions from your own notes.</p>
            <EmptyState
                icon="📚"
                title="Create your first course"
                text="Each course keeps its own notes, concepts and quiz history."
            >
                {form}
                {<p className="small" style={{"color": "var(--red)", "marginTop": "8px"}}>
                    {create_error}
                </p>
                    if create_error != ""
                    else None}
            </EmptyState>
        </div>;
    }
    return <div>
        <div className="row between" style={{"marginBottom": "18px"}}>
            <div>
                <h1>Overview</h1>
                <p className="muted" style={{"margin": "0"}}>Your courses at a glance.</p>
            </div>
            {<div className="card stat" style={{"padding": "10px 16px", "textAlign": "right"}}>
                <div style={{"fontSize": "1.3rem", "fontWeight": "800"}}>🔥 {streak.current} day{""
                        if streak.current == 1
                        else "s"}</div>
                <div className="small muted">study streak · best {streak.best}</div>
            </div>
                if streak is not None
                else None}
        </div>
        <div className="grid three">
            {[
                <Link
                    key={c.id}
                    to={"/course/" + c.id + "/notes"}
                    className="card"
                    style={{"color": "var(--text)", "textDecoration": "none"}}
                >
                    <div className="row between">
                        <h3 style={{"margin": "0"}}>{c.name}</h3>
                        {<span className="badge accent">{c.due_count} due</span>
                            if c.due_count > 0
                            else None}
                    </div>
                    <div className="course-stats">
                        <span>📄 {c.note_count} notes</span>
                        <span>🧠 {c.concept_count} concepts</span>
                    </div>
                    <div style={{"marginTop": "12px"}}>
                        <div className="row between small muted">
                            <span>Mastery</span>
                            <span>{pct(c.mastery)}</span>
                        </div>
                        <Meter
                            value={c.mastery}
                            color={"var(--green)" if c.mastery >= 0.75 else ("var(--yellow)" if c.mastery >= 0.4 else "var(--red)")}
                        />
                    </div>
                </Link>
                for c in courses
            ]}
        </div>
        <div className="card" style={{"marginTop": "20px"}}>
            <h3>Add another course</h3>
            {form}
            {<p className="small" style={{"color": "var(--red)", "marginTop": "8px"}}>
                {create_error}
            </p>
                if create_error != ""
                else None}
        </div>
    </div>;
}
