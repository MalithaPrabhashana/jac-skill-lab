impl page(id: str, tab: str) -> JsxPage {
    has course: CourseView | None = None;
    has error: str = "";
    has editing: bool = False;
    has draft: str = "";
    has confirming: bool = False;
    has busy: bool = False;
    has actionError: str = "";

    async def load {
        error = "";
        try {
            found: CourseView = await get_course(id);
            course = found;
        } except RemoteError as e {
            error = error_text(e);
        }
    }

    async can with [id] entry {
        course = None;
        editing = False;
        confirming = False;
        await load();
    }

    async def save_name(e: any) {
        e.preventDefault();
        busy = True;
        actionError = "";
        try {
            found: CourseView = await rename_course(id, draft);
            course = found;
            editing = False;
            courses_changed();
        } except RemoteError as err {
            actionError = error_text(err);
        }
        busy = False;
    }

    async def remove {
        busy = True;
        actionError = "";
        try {
            await delete_course(id);
            courses_changed();
            navigate("/");
        } except RemoteError as err {
            actionError = error_text(err);
        }
        busy = False;
    }

    if error != "" {
        return <div className="page"><ErrorBox message={error} onRetry={load} /></div>;
    }
    if course is None {
        return <div className="page"><Spinner label="Opening the course" /></div>;
    }
    c: CourseView = course;
    body = <NotesTab courseId={id} />;
    if tab == "map" {
        body = <ConceptMapTab courseId={id} />;
    } elif tab == "quiz" {
        body = <QuizTab courseId={id} />;
    } elif tab == "tutor" {
        body = <TutorTab courseId={id} />;
    } elif tab == "progress" {
        body = <ProgressTab courseId={id} />;
    }
    return <div className="page course-page">
        <div className="course-head">
            {(<form className="inline-form" onSubmit={save_name}>
                <input
                    value={draft}
                    aria-label="Course name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button
                    className="btn btn-primary btn-small"
                    type="submit"
                    disabled={busy}
                >Save</button>
                <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </form>)
                if editing
                else (<div className="title-row">
                    <h1>{c.name}</h1>
                    <div className="row-gap">
                        <button
                            className="btn btn-ghost btn-small"
                            onClick={lambda {
                                draft = c.name;
                                editing = True;
                                confirming = False;
                            }}
                        >Rename</button>
                        <button
                            className="btn btn-ghost btn-small danger-text"
                            onClick={lambda { confirming = True; }}
                        >Delete</button>
                    </div>
                </div>)}
            {(<div className="confirm-bar" role="alert">
                <span>Delete <b>
                        {c.name}
                    </b> with all its notes, concepts, quizzes and chat? This cannot be undone.</span>
                <div className="row-gap">
                    <button className="btn btn-danger btn-small" disabled={busy} onClick={remove}>
                        {"Deleting..." if busy else "Delete course"}
                    </button>
                    <button
                        className="btn btn-ghost btn-small"
                        onClick={lambda { confirming = False; }}
                    >Keep it</button>
                </div>
            </div>)
                if confirming
                else None}
            {<ErrorBox message={actionError} /> if actionError != "" else None}
        </div>
        <div className="tabs" role="tablist">
            {[
                <Link
                    key={t[0]}
                    to={f"/course/{id}/{t[0]}"}
                    role="tab"
                    className={"tab" + (" active" if t[0] == tab else "")}
                >{t[1]}</Link>
                for t in TABS
            ]}
        </div>
        <section className="tab-body">{body}</section>
    </div>;
}
