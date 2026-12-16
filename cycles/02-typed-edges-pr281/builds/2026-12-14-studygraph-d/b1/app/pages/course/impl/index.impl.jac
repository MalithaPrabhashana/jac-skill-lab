impl page(*rest: str) -> JsxPage {
    course_id = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";

    has course: CourseInfo | None = None;
    has error: str = "";
    has editing: bool = False;
    has confirm_delete: bool = False;
    has edit_name: str = "";
    has edit_description: str = "";
    has edit_error: str = "";

    async def load {
        try {
            got = await get_course(course_id);
            course = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async def save(e: any) {
        e.preventDefault();
        try {
            got = await update_course(course_id, edit_name, edit_description);
            course = got;
            editing = False;
            courses_changed();
        } except RemoteError as err {
            edit_error = err.detail;
        }
    }

    async def remove_course {
        try {
            await delete_course(course_id);
            courses_changed();
            navigate("/");
        } except RemoteError as err {
            edit_error = err.detail;
        }
    }

    async can with [course_id] entry {
        course = None;
        error = "";
        await load();
    }

    tabs = [
        ("notes", "📄", "Notes"),
        ("map", "🕸️", "Concept Map"),
        ("quiz", "🎯", "Quiz"),
        ("tutor", "💬", "Tutor"),
        ("progress", "📈", "Progress"),
    ];

    if error != "" {
        return <div className="stack">
            <ErrorBox message={error} on_retry={load} />
            <div><Link to="/" className="btn">Back to dashboard</Link></div>
        </div>;
    }
    if course is None {
        return <Loading text="Opening course…" />;
    }
    body = <NotesTab key={course_id} course_id={course_id} on_change={load} />;
    if tab == "map" {
        body = <ConceptMapTab key={course_id} course_id={course_id} />;
    } elif tab == "quiz" {
        body = <QuizTab key={course_id} course_id={course_id} on_change={load} />;
    } elif tab == "tutor" {
        body = <TutorTab key={course_id} course_id={course_id} course_name={course.name} />;
    } elif tab == "progress" {
        body = <ProgressTab key={course_id} course_id={course_id} />;
    }
    return <div>
        <div className="course-head">
            <div className="grow">
                <h1>{course.name}</h1>
                <p className="muted" style={{"marginBottom": "0"}}>{course.description + " · "
                        if course.description != ""
                        else ""}{plural(course.note_count, "note")} · {plural(
                        course.concept_count, "concept"
                    )} · {course.due_count} due for review
                </p>
            </div>
            <div className="row">
                {<LevelPill level={level_of(course.mastery)} mastery={course.mastery} />
                    if course.concept_count > 0
                    else None}
                <button
                    className="btn small"
                    onClick={lambda {
                        edit_name = course.name;
                        edit_description = course.description;
                        edit_error = "";
                        editing = True;
                    }}
                >Edit</button>
                <button
                    className="btn small danger"
                    onClick={lambda { confirm_delete = True; }}
                >Delete</button>
            </div>
        </div>
        <nav className="tabs" aria-label="Course sections">
            {[
                <Link
                    key={t[0]}
                    to={f"/course/{course_id}/{t[0]}"}
                    className={"tab active" if tab == t[0] else "tab"}
                ><span aria-hidden="true">{t[1]}</span>{t[2]}</Link>
                for t in tabs
            ]}
        </nav>
        {body}
        {<Modal title="Edit course" on_close={lambda { editing = False; }} narrow={True}>
            <form className="stack" onSubmit={save}>
                <label className="field">Name<input
                        value={edit_name}
                        onInput={lambda (e: any) { edit_name = e.target.value; }}
                    /></label>
                <label className="field">Description<input
                        value={edit_description}
                        onInput={lambda (e: any) { edit_description = e.target.value; }}
                    /></label>
                {<span className="small" style={{"color": "var(--danger)"}}>{edit_error}</span>
                    if edit_error != ""
                    else None}
                <div className="row">
                    <button className="btn primary" type="submit">Save</button>
                </div>
            </form>
        </Modal>
            if editing
            else None}
        {<Modal
            title="Delete this course?"
            on_close={lambda { confirm_delete = False; }}
            narrow={True}
        >
            <p>This permanently deletes <b>
                    {course.name}
                </b> with all its notes, concepts, quiz history and chat.</p>
            {<span className="small" style={{"color": "var(--danger)"}}>{edit_error}</span>
                if edit_error != ""
                else None}
            <div className="row">
                <button className="btn danger solid" onClick={remove_course}>Delete course</button>
                <button className="btn" onClick={lambda { confirm_delete = False; }}>Cancel</button>
            </div>
        </Modal>
            if confirm_delete
            else None}
    </div>;
}
