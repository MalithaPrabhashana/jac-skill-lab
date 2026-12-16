impl page(*rest: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has error: str = "";
    has bump: int = 0;
    has renaming: bool = False;
    has draft: str = "";

    course_id = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";

    async def load {
        try {
            c: CourseInfo = await get_course(course_id);
            course = c;
            error = "";
            localStorage.setItem("sg_last", course_id);
        } except RemoteError as ex {
            course = None;
            error = ex.detail;
        }
    }

    async can with [course_id] entry {
        renaming = False;
        await load();
    }

    async def changed {
        bump = bump + 1;
        await load();
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            c: CourseInfo = await rename_course(course_id, draft);
            course = c;
            renaming = False;
            bump = bump + 1;
        } except RemoteError as ex {
            error = ex.detail;
        }
    }

    async def drop_course {
        name = course.name if course else "this course";
        if not window.confirm(
            "Delete "
                + name
                + " and all of its notes, concepts, quizzes and chat? This can't be undone.",
        ) {
            return;
        }
        try {
            await delete_course(course_id);
            localStorage.removeItem("sg_last");
            navigate("/");
        } except RemoteError as ex {
            error = ex.detail;
        }
    }

    body: any = None;
    if tab == "notes" {
        body = <NotesTab course_id={course_id} onChanged={changed} />;
    } elif tab == "map" {
        body = <ConceptMapTab course_id={course_id} onChanged={changed} />;
    } elif tab == "quiz" {
        body = <QuizTab course_id={course_id} onChanged={changed} />;
    } elif tab == "tutor" {
        body = <TutorTab course_id={course_id} />;
    } elif tab == "progress" {
        body = <ProgressTab course_id={course_id} />;
    } else {
        body = <EmptyState
            icon="🚧"
            title="Coming soon"
            text="This part of StudyGraph is still being built."
        />;
    }

    return <Shell current={course_id} refresh={bump}>
        {<ErrorBox message={error} onRetry={load} title="Couldn't open this course" />
            if error != "" and course is None
            else None}
        {<div>
            <div className="course-head">
                {<form className="row" onSubmit={save_name}>
                    <input
                        className="input"
                        value={draft}
                        maxLength={80}
                        autoFocus={True}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                        aria-label="Course name"
                    />
                    <button className="btn primary small" type="submit">Save</button>
                    <button
                        className="btn small"
                        type="button"
                        onClick={lambda { renaming = False; }}
                    >Cancel</button>
                </form>
                    if renaming
                    else <h1>{course.name if course else ""}</h1>}
                <span className="spacer"></span>
                {<span className="muted small">
                    {str(course.notes)
                        + " notes · "
                        + str(course.concepts)
                        + " concepts · "
                        + pct(course.mastery)
                        + " mastery"}
                </span>
                    if course
                    else None}
                <button
                    className="btn small ghost"
                    onClick={lambda {
                        draft = course.name if course else "";
                        renaming = True;
                    }}
                >Rename</button>
                <button className="btn small ghost danger" onClick={drop_course}>Delete</button>
            </div>
            <nav className="tabs">
                {[
                    <Link
                        key={t[0]}
                        to={"/course/" + course_id + "/" + t[0]}
                        className={"on" if t[0] == tab else ""}
                    >{t[1]}</Link>
                    for t in TABS
                ]}
            </nav>
            {body}
        </div>
            if course is not None
            else None}
        {<Spinner label="Opening course…" /> if course is None and error == "" else None}
    </Shell>;
}
