impl page -> JsxPage {
    has courses: list[CourseView] | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            courses = await list_courses(tz());
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with entry {
        document.title = "StudyGraph";
        await load();
    }

    if courses is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Loading your courses" />;
    }
    if len(courses) == 0 {
        return <Empty
            title="Create your first course"
            text="A course holds its own notes, concept map, quizzes and tutor. Use New course in the sidebar to add one, for example Biology 101."
        />;
    }
    return <div className="stack">
        <h1>Your courses</h1>
        <ul className="course-grid">
            {[
                <li key={c.id}>
                    <Link className="card course-card" to={f"/course/{c.id}/notes"}>
                        <h2>{c.name}</h2>
                        <p>
                            {f"{c.notes} {'note' if c.notes == 1 else 'notes'}, {c.concepts} "
                                f"{'concept' if c.concepts == 1 else 'concepts'}"}
                        </p>
                        <div className="progress thin">
                            <span
                                className={"fill " + band_of(c.mastery).name}
                                style={{"width": percent(c.mastery)}}
                            />
                        </div>
                        <p>
                            {f"{percent(c.mastery)} mastery"
                                + (f", {c.due} due" if c.due > 0 else "")}
                        </p>
                    </Link>
                </li>
                for c in courses
            ]}
        </ul>
    </div>;
}
