impl page -> JsxPage {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has saving: bool = False;
    has formError: str = "";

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

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            formError = "Give the course a name.";
            return;
        }
        saving = True;
        formError = "";
        try {
            made: CourseView = await create_course(name);
            courses_changed();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            formError = error_text(err);
        }
        saving = False;
    }

    form = <form className="inline-form" onSubmit={add}>
        <input
            value={draft}
            placeholder="Course name, e.g. Biology 101"
            aria-label="Course name"
            onInput={lambda (e: any) { draft = e.target.value; }}
        />
        <button className="btn btn-primary" type="submit" disabled={saving}>
            {"Creating..." if saving else "Create course"}
        </button>
    </form>;

    if loading and len(courses) == 0 {
        return <div className="page"><Spinner label="Loading your courses" /></div>;
    }
    if error != "" {
        return <div className="page"><ErrorBox message={error} onRetry={load} /></div>;
    }
    if len(courses) == 0 {
        return <div className="page">
            <EmptyState
                icon="📚"
                title="Welcome to StudyGraph"
                text="Create your first course, then upload your lecture notes to get started."
            >
                {form}
                {<div className="form-error">{formError}</div> if formError != "" else None}
            </EmptyState>
        </div>;
    }
    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Your courses</h1>
                <p
                    className="muted"
                >Pick a course to upload notes, explore its concept map, take a quiz or ask the tutor.</p>
            </div>
        </div>
        <div className="card-grid">
            {[
                <Link key={c.id} to={f"/course/{c.id}/notes"} className="course-card">
                    <div className="course-card-top">
                        <span
                            className="dot"
                            style={{"background": mastery_color(c.mastery) if c.concept_count > 0 else "var(--muted-2)"}}
                        />
                        <h3>{c.name}</h3>
                    </div>
                    <div className="stats-row">
                        <span><b>{c.note_count}</b> notes</span>
                        <span><b>{c.concept_count}</b> concepts</span>
                        <span><b>{pct(c.mastery) if c.concept_count > 0 else "-"}</b> mastery</span>
                    </div>
                    <div className="meter">
                        <span
                            style={{"width": pct(c.mastery), "background": mastery_color(c.mastery)}}
                        />
                    </div>
                    {<div className="due-line">{c.due_count} concepts due for review</div>
                        if c.due_count > 0 and c.concept_count > 0
                        else None}
                </Link>
                for c in courses
            ]}
        </div>
        <div className="panel">
            <h3>New course</h3>
            {form}
            {<div className="form-error">{formError}</div> if formError != "" else None}
        </div>
    </div>;
}
