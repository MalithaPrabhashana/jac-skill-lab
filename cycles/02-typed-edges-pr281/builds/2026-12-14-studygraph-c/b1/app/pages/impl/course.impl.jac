impl tab_title(t: str) -> str {
    if t == "notes" {
        return "Notes";
    }
    if t == "map" {
        return "Concept Map";
    }
    if t == "quiz" {
        return "Quiz";
    }
    if t == "tutor" {
        return "Tutor";
    }
    return "Progress";
}

impl initial_tab -> str {
    params: any = new(URLSearchParams, window.location.search);
    asked: any = params.get("tab");
    if asked is not None and asked is not JsNull and str(asked) in TABS {
        return str(asked);
    }
    return "notes";
}

impl page(id: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has error: str = "";
    has tab: str = initial_tab();
    has editing: bool = False;
    has edit_name: str = "";
    has edit_desc: str = "";
    has edit_error: str = "";

    async def load {
        try {
            got: CourseInfo = await get_course(id);
            course = got;
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async def changed {
        await load();
        window.dispatchEvent(new(Event, "sg:courses"));
    }

    def choose(t: str) {
        tab = t;
        window.history.replaceState(JsNull, "", window.location.pathname + "?tab=" + t);
    }

    async def save_edit(e: any) {
        e.preventDefault();
        try {
            await update_course(id, edit_name, edit_desc);
            editing = False;
            await changed();
        } except RemoteError as err {
            edit_error = error_text(err);
        }
    }

    async def remove {
        if course is None {
            return;
        }
        if not window.confirm(
            f"Delete the course “{course.name}” with all its notes, concepts, quizzes and chat? "
            f"This cannot be undone.",
        ) {
            return;
        }
        try {
            await delete_course(id);
            window.dispatchEvent(new(Event, "sg:courses"));
            navigate("/");
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    async can with [id] entry {
        course = None;
        error = "";
        tab = initial_tab();
        await load();
    }

    if error != "" and course is None {
        return <div className="page"><ErrorBox message={error} on_retry={load} /></div>;
    }
    if course is None {
        return <div className="page"><Spinner label="Opening course…" /></div>;
    }

    panel: any = None;
    if tab == "notes" {
        panel = <NotesTab course_id={id} on_changed={changed} />;
    } elif tab == "quiz" {
        panel = <QuizTab course_id={id} on_changed={changed} />;
    } elif tab == "tutor" {
        panel = <TutorTab course_id={id} />;
    } elif tab == "progress" {
        panel = <ProgressTab course_id={id} />;
    } elif tab == "map" {
        panel = <ConceptMap course_id={id} on_changed={changed} />;
    } else {
        panel = <EmptyState
            icon="🛠"
            title="Coming soon"
            text="This part of StudyGraph is being built."
        />;
    }

    return <div className="page">
        <header className="course-head">
            <div className="course-title">
                {(<form className="edit-course" onSubmit={save_edit}>
                    <input
                        value={edit_name}
                        maxLength={80}
                        onInput={lambda (e: any) { edit_name = e.target.value; }}
                        aria-label="Course name"
                    />
                    <input
                        value={edit_desc}
                        maxLength={300}
                        onInput={lambda (e: any) { edit_desc = e.target.value; }}
                        placeholder="Description"
                        aria-label="Course description"
                    />
                    <button className="btn btn-primary small" type="submit">Save</button>
                    <button
                        className="btn btn-ghost small"
                        type="button"
                        onClick={lambda { editing = False; }}
                    >Cancel</button>
                    {<span className="form-error">{edit_error}</span> if edit_error != "" else None}
                </form>)
                    if editing
                    else (<div>
                        <h1>{course.name}</h1>
                        {<p className="muted">{course.description}</p>
                            if course.description != ""
                            else None}
                    </div>)}
            </div>
            <div className="course-stats">
                <div className="stat">
                    <strong>{str(course.note_count)}</strong>
                    <span>notes</span>
                </div>
                <div className="stat">
                    <strong>{str(course.concept_count)}</strong>
                    <span>concepts</span>
                </div>
                <div className="stat">
                    <strong>{pct(course.mastery)}</strong>
                    <span>mastery</span>
                </div>
                <div className="stat"><strong>{str(course.due_count)}</strong><span>due</span></div>
                <div className="head-actions">
                    <button
                        className="btn btn-ghost small"
                        onClick={lambda {
                            edit_name = course.name;
                            edit_desc = course.description;
                            edit_error = "";
                            editing = True;
                        }}
                    >Rename</button>
                    <button className="btn btn-ghost small danger" onClick={remove}>Delete</button>
                </div>
            </div>
        </header>
        <nav className="tabs" role="tablist">
            {[
                <button
                    key={t}
                    role="tab"
                    aria-selected={tab == t}
                    className={"tab" + (" active" if tab == t else "")}
                    onClick={lambda { choose(t); }}
                >{tab_title(t)}</button>
                for t in TABS
            ]}
        </nav>
        {panel}
    </div>;
}
