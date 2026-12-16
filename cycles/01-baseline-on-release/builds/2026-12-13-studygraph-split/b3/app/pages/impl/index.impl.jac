impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            courses = await list_courses();
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        if name.strip() == "" {
            return;
        }
        busy = True;
        try {
            made = await create_course(name.strip());
            busy = False;
            emit_courses_changed();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    if loading {
        return <Spinner label="Loading your courses..." />;
    }
    if error != "" {
        return <ErrorBox message={error} retry={load} />;
    }
    if len(courses) == 0 {
        return <EmptyState
            icon="📚"
            title="Welcome to StudyGraph"
            text="Create your first course, then upload your lecture notes to get started."
        >
            <form className="row" style={{"justifyContent": "center"}} onSubmit={create}>
                <input
                    className="input"
                    style={{"maxWidth": "280px"}}
                    placeholder="e.g. Biology 101"
                    value={name}
                    aria-label="Course name"
                    onInput={lambda (e: any) { name = e.target.value; }}
                />
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy or name.strip() == ""}
                >Create course</button>
            </form>
        </EmptyState>;
    }
    return <div className="stack">
        <div>
            <h1>Your courses</h1>
            <p
                className="muted"
            >Pick a course to see its notes, concept map, quizzes, tutor and progress.</p>
        </div>
        <div className="grid-2">
            {[
                <Link
                    key={c.id}
                    to={f"/course/{c.id}/notes"}
                    className="card"
                    style={{"color": "var(--text)"}}
                >
                    <h2>{c.name}</h2>
                    <div className="row small muted">
                        <span>{c.note_count} notes</span>
                        <span>·</span>
                        <span>{c.concept_count} concepts</span>
                        <span>·</span>
                        <span>{pct(c.mastery)} mastery</span>
                    </div>
                </Link>
                for c in courses
            ]}
        </div>
    </div>;
}
