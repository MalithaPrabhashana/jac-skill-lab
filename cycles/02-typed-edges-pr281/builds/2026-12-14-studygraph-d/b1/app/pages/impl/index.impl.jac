impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has description: str = "";
    has form_error: str = "";
    has saving: bool = False;

    async def load {
        try {
            got = await list_courses();
            courses = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def create(e: any) {
        e.preventDefault();
        saving = True;
        try {
            made = await create_course(name, description);
            courses_changed();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async can with entry {
        await load();
    }

    new_course_form = <form
        className="card stack"
        onSubmit={create}
        style={{"maxWidth": "520px", "width": "100%", "margin": "0 auto", "textAlign": "left"}}
    >
        <h3>Create a course</h3>
        <label className="field">Course name
            <input
                value={name}
                placeholder="e.g. Biology 101"
                onInput={lambda (e: any) { name = e.target.value; }}
            /></label>
        <label className="field">Description (optional)<input
                value={description}
                placeholder="What is this course about?"
                onInput={lambda (e: any) { description = e.target.value; }}
            /></label>
        {<span className="small" style={{"color": "var(--danger)"}}>{form_error}</span>
            if form_error != ""
            else None}
        <div>
            <button className="btn primary" type="submit" disabled={saving}>
                {"Creating…" if saving else "Create course"}
            </button>
        </div>
    </form>;

    if loading {
        return <Loading text="Loading your courses…" />;
    }
    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }
    if not courses {
        return <div className="stack">
            <EmptyState
                icon="📚"
                title="Welcome to StudyGraph"
                text="Create your first course, then upload your lecture notes to get started."
            />
            {new_course_form}
        </div>;
    }
    return <div className="stack" style={{"gap": "22px"}}>
        <div><h1>Dashboard</h1><p className="muted">Pick a course to keep studying.</p></div>
        <StudyOverview />
        <div className="grid">
            {[
                <Link
                    key={c.id}
                    to={f"/course/{c.id}/notes"}
                    className="card"
                    style={{"color": "inherit", "textDecoration": "none"}}
                >
                    <div className="row between">
                        <h3 style={{"margin": "0"}}>{c.name}</h3>
                        {<LevelPill level={level_of(c.mastery)} mastery={c.mastery} />
                            if c.concept_count > 0
                            else <span className="pill">New</span>}
                    </div>
                    <p className="muted small" style={{"minHeight": "1.5em"}}>{c.description}</p>
                    <Meter value={c.mastery} level={level_of(c.mastery)} />
                    <p
                        className="small muted"
                        style={{"marginTop": "10px", "marginBottom": "0"}}
                    >{plural(c.note_count, "note")} · {plural(
                            c.concept_count, "concept"
                        )} · {c.due_count} due
                    </p>
                </Link>
                for c in courses
            ]}
        </div>
    </div>;
}
