impl Overview -> JsxElement {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    async def load {
        error = "";
        try {
            got: list[CourseView] = await list_courses();
            courses = got;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <div className="page">
        <h1>Welcome back</h1>
        <p
            className="muted"
        >Pick a course from the sidebar, or create one to start uploading notes.</p>
        {<Spinner /> if loading else None}
        {<ErrorBox message={error} onRetry={lambda { load() }} /> if error != "" else None}
        {<EmptyState
            icon="🎓"
            title="Create your first course"
            text="Courses keep their own notes, concept map, quizzes and tutor chat. Use the box in the sidebar to add one, for example “Biology 101”."
        />
            if not loading and error == "" and len(courses) == 0
            else None}
        <div className="course-grid">
            {[
                <button
                    key={c.id}
                    className="course-card card"
                    onClick={lambda { navigate("/course/" + c.id + "/notes"); }}
                >
                    <div className="course-card-name">{c.name}</div>
                    <div className="muted small">{count(c.note_count, "note")} · {count(
                            c.concept_count, "concept"
                        )} · {c.due_count} due</div>
                    <div className="bar">
                        <div
                            className="bar-fill"
                            style={{"width": str(int(c.mastery * 100)) + "%"}}
                        />
                    </div>
                    <div className="muted small">{int(c.mastery * 100)}% mastery</div>
                </button>
                for c in courses
            ]}
        </div>
    </div>;
}

impl page -> JsxPage {
    return <Shell active="" version={0}><Overview /></Shell>;
}
