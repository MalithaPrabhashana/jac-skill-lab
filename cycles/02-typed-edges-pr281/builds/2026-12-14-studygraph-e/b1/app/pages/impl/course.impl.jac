impl page(id: str, tab: str) -> JsxPage {
    has course: CourseView | None = None;
    has loading: bool = True;
    has problem: str = "";
    has editing: bool = False;
    has draft: str = "";
    has tries: int = 0;

    async can with [id, tries] entry {
        loading = True;
        problem = "";
        try {
            got = await list_courses();
            found = [c for c in got if c.id == id];
            course = found[0] if len(found) > 0 else None;
        } except RemoteError as err {
            problem = error_text(err);
        }
        loading = False;
    }

    async def rename(e: any) {
        e.preventDefault();
        try {
            done: CourseView = await rename_course(id, draft);
            course = done;
            editing = False;
            window.dispatchEvent(new(CustomEvent, "sg-courses"));
        } except RemoteError as err {
            problem = error_text(err);
        }
    }

    async def drop {
        if not window.confirm(
            "Delete this course with all its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(id);
            window.dispatchEvent(new(CustomEvent, "sg-courses"));
            navigate("/");
        } except RemoteError as err {
            problem = error_text(err);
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
        if problem != "" {
            return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
        }
        return <EmptyState
            icon="🔍"
            title="Course not found"
            text="This course does not exist or belongs to someone else."
        ><Link className="btn" to="/">Back to your courses</Link></EmptyState>;
    }
    body = <NotesTab courseId={id} />;
    if tab == "map" {
        body = <MapTab courseId={id} />;
    } elif tab == "quiz" {
        body = <QuizTab courseId={id} />;
    } elif tab == "tutor" {
        body = <TutorTab courseId={id} />;
    } elif tab == "progress" {
        body = <ProgressTab courseId={id} />;
    }
    return <div>
        <div className="course-head">
            {<form className="row" onSubmit={rename}>
                <input
                    className="input"
                    autoFocus={True}
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button className="btn primary small" type="submit">Save</button>
                <button
                    className="btn ghost small"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </form>
                if editing
                else <h1>{course.name}</h1>}
            <span className="spacer"></span>
            {None
                if editing
                else <button
                    className="btn ghost small"
                    onClick={lambda {
                        draft = course.name;
                        editing = True;
                    }}
                >Rename</button>}
            <button className="btn ghost small danger" onClick={drop}>Delete</button>
        </div>
        <ErrorBox message={problem} />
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
        {body}
    </div>;
}
