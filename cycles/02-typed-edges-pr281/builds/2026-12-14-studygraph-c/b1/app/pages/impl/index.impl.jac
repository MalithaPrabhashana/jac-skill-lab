impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has error: str = "";

    async def load {
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def new_course {
        window.dispatchEvent(new(Event, "sg:new-course"));
    }

    total_due = sum([c.due_count for c in courses]);
    total_concepts = sum([c.concept_count for c in courses]);

    body: any = None;
    if loading {
        body = <Spinner label="Loading your courses…" />;
    } elif error != "" {
        body = <ErrorBox message={error} on_retry={load} />;
    } elif len(courses) == 0 {
        body = <EmptyState
            icon="📚"
            title="Create your first course"
            text="A course holds its own notes, concept map, quizzes and tutor chat. Start with something like “Biology 101”."
        >
            <button className="btn btn-primary" onClick={new_course}>＋ New course</button>
        </EmptyState>;
    } else {
        body = <div className="course-grid">
            {[
                <Link key={c.id} to={"/course/" + c.id} className="course-card card">
                    <div className="course-card-top">
                        <h3>{c.name}</h3>
                        {<span className="badge-count">{str(c.due_count)} due</span>
                            if c.due_count > 0
                            else None}
                    </div>
                    <p className="muted small">
                        {c.description if c.description != "" else "No description"}
                    </p>
                    <div className="meter">
                        <div
                            className={"meter-fill " + mastery_band(c.mastery, 1 if c.mastery > 0.0 else 0)}
                            style={{"width": pct(c.mastery)}}
                        ></div>
                    </div>
                    <div className="course-card-foot muted small">
                        <span>{str(c.note_count)} notes</span>
                        <span>{str(c.concept_count)} concepts</span>
                        <span>{pct(c.mastery)} mastery</span>
                    </div>
                </Link>
                for c in courses
            ]}
            <button className="course-card card add-card" onClick={new_course}><span
                >＋</span> New course</button>
        </div>;
    }

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Overview</h1>
                <p className="muted">
                    {f"{len(courses)} courses · {total_concepts} concepts · {total_due} due for "
                        f"review"
                        if len(courses) > 0
                        else "Welcome to StudyGraph."}
                </p>
            </div>
        </header>
        {body}
    </div>;
}
