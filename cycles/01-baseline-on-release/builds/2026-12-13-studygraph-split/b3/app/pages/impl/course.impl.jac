impl page(id: str, tab: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has loading: bool = True;
    has error: str = "";
    has renaming: bool = False;
    has draft: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            course = await get_course(id);
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        await load();
    }

    async def save_name(e: any) {
        e.preventDefault();
        if draft.strip() == "" {
            return;
        }
        try {
            course = await rename_course(id, draft.strip());
            renaming = False;
            emit_courses_changed();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def remove_course {
        if not window.confirm(
            "Delete this course with all its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(id);
            emit_courses_changed();
            navigate("/");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    tabs = [
        ("notes", "Notes"),
        ("map", "Concept Map"),
        ("quiz", "Quiz"),
        ("tutor", "Tutor"),
        ("progress", "Progress"),
    ];

    if loading and course is None {
        return <Spinner label="Loading course..." />;
    }
    if course is None {
        return <ErrorBox message={error or "Course not found."} retry={load} />;
    }
    return <div>
        <div className="course-head">
            {<form className="row" onSubmit={save_name}>
                <input
                    className="input"
                    style={{"maxWidth": "320px"}}
                    value={draft}
                    aria-label="Course name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button className="btn primary small" type="submit">Save</button>
                <button
                    className="btn small"
                    type="button"
                    onClick={lambda { renaming = False; }}
                >Cancel</button>
            </form>
                if renaming
                else <h1 style={{"margin": "0"}}>{course.name}</h1>}
            <div className="row">
                <button
                    className="btn ghost small"
                    onClick={lambda {
                        draft = course.name;
                        renaming = True;
                    }}
                >Rename</button>
                <button className="btn ghost small danger" onClick={remove_course}>Delete</button>
            </div>
        </div>
        <nav className="tabs">
            {[
                <Link
                    key={t[0]}
                    to={f"/course/{id}/{t[0]}"}
                    className={"tab active" if t[0] == tab else "tab"}
                >{t[1]}</Link>
                for t in tabs
            ]}
        </nav>
        {<NotesTab key={id} course_id={id} /> if tab == "notes" else None}
        {<MapTab key={id} course_id={id} /> if tab == "map" else None}
        {<QuizTab key={id} course_id={id} /> if tab == "quiz" else None}
        {<TutorTab key={id} course_id={id} /> if tab == "tutor" else None}
        {<ProgressTab key={id} course_id={id} /> if tab == "progress" else None}
        {<EmptyState
            icon="🤔"
            title="Page not found"
            text="That tab doesn't exist. Pick one of the tabs above."
        />
            if tab not in ["notes", "map", "quiz", "tutor", "progress"]
            else None}
    </div>;
}
