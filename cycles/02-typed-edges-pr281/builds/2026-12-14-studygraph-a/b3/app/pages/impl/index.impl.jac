impl page -> JsxPage {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";

    async def load {
        loading = True;
        try {
            courses = await list_courses();
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        if draft.strip() == "" {
            return;
        }
        try {
            made = await create_course(draft.strip());
            draft = "";
            emit("sg:courses");
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    form = <form className="inline-form" onSubmit={add}>
        <input
            value={draft}
            maxLength={80}
            placeholder="Course name, e.g. Biology 101"
            onInput={lambda (e: any) { draft = e.target.value; }}
        />
        <button className="btn btn-primary" type="submit">Create course</button>
    </form>;

    if loading {
        return <div className="page"><Spinner label="Loading your courses…" /></div>;
    }
    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Your courses</h1>
                <p
                    className="muted"
                >Each course keeps its own notes, concepts, quizzes and tutor chat.</p>
            </div>
        </div>
        {<ErrorBox message={error} onRetry={load} /> if error != "" else None}
        {<EmptyState
            icon="📚"
            title="Create your first course"
            text="Courses hold your lecture notes. Make one, then upload your first notes to get started."
        >{form}</EmptyState>
            if len(courses) == 0 and error == ""
            else None}
        {<div className="card-grid">
            {[
                <Link key={c.id} to={f"/course/{c.id}/notes"} className="course-card">
                    <div className="course-card-name">{c.name}</div>
                    <div className="course-card-stats">
                        <span><b>{c.notes}</b> notes</span>
                        <span><b>{c.concepts}</b> concepts</span>
                        <span><b>{int(c.mastery * 100)}%</b> mastery</span>
                    </div>
                    <div className="bar">
                        <div
                            className="bar-fill"
                            style={{"width": f"{int(c.mastery * 100)}%"}}
                        ></div>
                    </div>
                </Link>
                for c in courses
            ]}
        </div>
            if len(courses) > 0
            else None}
        {<div className="card add-card"><h3>Add another course</h3>{form}</div>
            if len(courses) > 0
            else None}
    </div>;
}
