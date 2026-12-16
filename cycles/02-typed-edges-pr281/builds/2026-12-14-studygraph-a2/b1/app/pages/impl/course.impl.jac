impl page(*rest: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has loading: bool = True;
    has error: str = "";
    has editing: bool = False;
    has draft: str = "";
    has confirming: bool = False;
    has working: bool = False;
    has actionError: str = "";

    id = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";

    async def load {
        loading = True;
        error = "";
        try {
            found: CourseInfo = await get_course(id);
            course = found;
        } except Exception as e {
            course = None;
            error = error_text(e);
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        confirming = False;
        await load();
    }

    async def save(e: any) {
        e.preventDefault();
        if draft.strip() == "" {
            return;
        }
        working = True;
        actionError = "";
        try {
            found: CourseInfo = await rename_course(id, draft);
            course = found;
            editing = False;
            courses_changed();
        } except Exception as ex {
            actionError = error_text(ex);
        }
        working = False;
    }

    async def remove_it {
        working = True;
        actionError = "";
        try {
            await delete_course(id);
            courses_changed();
            navigate("/");
        } except Exception as ex {
            actionError = error_text(ex);
        }
        working = False;
    }

    def start_edit {
        draft = course.name if course is not None else "";
        editing = True;
    }

    if loading and course is None {
        return <div className="page"><Spinner label="Loading course…" /></div>;
    }
    if course is None {
        return <div className="page">
            <ErrorBox message={error or "That course was not found."} onRetry={load} />
            <p><Link to="/">Back to your courses</Link></p>
        </div>;
    }

    body: any = None;
    if tab == "notes" {
        body = <NotesTab key={id} courseId={id} />;
    } elif tab == "map" {
        body = <ConceptMapTab key={id} courseId={id} />;
    } elif tab == "quiz" {
        body = <QuizTab key={id} courseId={id} />;
    } elif tab == "tutor" {
        body = <TutorTab key={id} courseId={id} />;
    } elif tab == "progress" {
        body = <ProgressTab key={id} courseId={id} />;
    } else {
        body = <EmptyState
            icon="🛠"
            title="Not built yet"
            text="This tab arrives in a later step."
        />;
    }

    return <div className="page course-page">
        <div className="page-head">
            {<form className="inline-form" onSubmit={save}>
                <input
                    autoFocus
                    value={draft}
                    maxLength={80}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button
                    className="btn btn-primary btn-small"
                    type="submit"
                    disabled={working}
                >Save</button>
                <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </form>
                if editing
                else <h1 className="course-title">{course.name}</h1>}
            {<div className="head-actions">
                <button className="btn btn-ghost btn-small" onClick={start_edit}>Rename</button>
                <button
                    className="btn btn-ghost btn-small danger"
                    onClick={lambda { confirming = True; }}
                >Delete</button>
            </div>
                if not editing
                else None}
        </div>
        {<div className="confirm" role="alertdialog">
            <span
            >Delete “{course.name}” with all its notes, concepts, quizzes and chat? This cannot be undone.</span>
            <button className="btn btn-danger btn-small" disabled={working} onClick={remove_it}>
                {"Deleting…" if working else "Delete course"}
            </button>
            <button
                className="btn btn-ghost btn-small"
                onClick={lambda { confirming = False; }}
            >Keep it</button>
        </div>
            if confirming
            else None}
        {<div className="form-error">{actionError}</div> if actionError != "" else None}
        <nav className="tabs" role="tablist">
            {[
                <Link
                    key={t[0]}
                    role="tab"
                    to={f"/course/{id}/{t[0]}"}
                    className={"tab" + (" active" if t[0] == tab else "")}
                >{t[1]}</Link>
                for t in TABS
            ]}
        </nav>
        <section className="tab-body">{body}</section>
    </div>;
}
