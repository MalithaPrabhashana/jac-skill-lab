impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has saving: bool = False;
    has addError: str = "";

    async def load {
        loading = True;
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
        await load();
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
            courses_changed();
            navigate(f"/course/{made.id}/notes");
        } except Exception as ex {
            addError = error_text(ex);
        }
        saving = False;
    }

    form = <form className="inline-form" onSubmit={add}>
        <input
            value={name}
            maxLength={80}
            placeholder="Course name, e.g. Biology 101"
            onInput={lambda (e: any) { name = e.target.value; }}
        />
        <button className="btn btn-primary" type="submit" disabled={saving or name.strip() == ""}>
            {"Creating…" if saving else "Create course"}
        </button>
    </form>;

    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Welcome back</h1>
                <p className="muted">Pick a course, or create a new one to upload notes.</p>
            </div>
        </div>
        {<Spinner label="Loading your courses…" /> if loading else None}
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        {<EmptyState
            icon="📚"
            title="Create your first course"
            text="A course holds its own notes, concept map, quizzes and tutor chat. Start with the class you are studying now."
        >
            {form}
            {<div className="form-error">{addError}</div> if addError != "" else None}
        </EmptyState>
            if not loading and error == "" and len(courses) == 0
            else None}
        {<div>
            <div className="cards">
                {[
                    <Link key={c.id} to={f"/course/{c.id}/notes"} className="card course-card">
                        <div className="course-card-title">{c.name}</div>
                        <div className="course-card-meta">
                            <span>{c.notes} {"note" if c.notes == 1 else "notes"}</span>
                            <span>{c.concepts} concepts</span>
                        </div>
                        <div className="meter" aria-label={f"Mastery {int(c.mastery * 100)}%"}>
                            <div
                                className="meter-fill"
                                style={{"width": f"{int(c.mastery * 100)}%"}}
                            ></div>
                        </div>
                        <div className="muted small">{int(c.mastery * 100)}% mastery</div>
                    </Link>
                    for c in courses
                ]}
            </div>
            <div className="card add-card">
                <h3>Add another course</h3>
                {form}
                {<div className="form-error">{addError}</div> if addError != "" else None}
            </div>
        </div>
            if not loading and len(courses) > 0
            else None}
    </div>;
}
