impl page(id: str, tab: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has loading: bool = True;
    has error: str = "";
    has renaming: bool = False;
    has draft: str = "";
    has listener: Ref[any] = Ref(None);

    async def load {
        try {
            course = await get_course(id);
            error = "";
        } except RemoteError as e {
            course = None;
            error = e.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        renaming = False;
        await load();
    }

    can with entry {
        listener.current = lambda (e: any) { asyncio.create_task(load()); };
        window.addEventListener("sg:courses", listener.current);
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            course = await rename_course(id, draft);
            renaming = False;
            notify_courses();
        } except RemoteError as err {
            window.alert(err.detail);
        }
    }

    async def remove_course {
        if course is None {
            return;
        }
        if not window.confirm(
            "Delete \""
                + course.name
                + "\" and all of its notes, concepts, quizzes and chat? This cannot be undone.",
        ) {
            return;
        }
        try {
            await delete_course(id);
            notify_courses();
            navigate("/");
        } except RemoteError as err {
            window.alert(err.detail);
        }
    }

    if loading and course is None {
        return <Spinner label="Loading course…" />;
    }
    if course is None {
        return <ErrorBox message={error} onRetry={load} title="Couldn't open this course" />;
    }
    c: CourseInfo = course;
    body = <EmptyState
        icon="🧭"
        title="Pick a tab"
        text="Choose Notes, Concept Map, Quiz, Tutor or Progress above."
    />;
    if tab == "notes" {
        body = <NotesTab course_id={id} />;
    } elif tab == "map" {
        body = <ConceptMapTab course_id={id} />;
    } elif tab == "quiz" {
        body = <QuizTab course_id={id} />;
    } elif tab == "tutor" {
        body = <TutorTab course_id={id} />;
    } elif tab == "progress" {
        body = <ProgressTab course_id={id} />;
    }
    return <div>
        <div className="course-head">
            <div style={{"minWidth": "0", "flex": "1"}}>
                {<form className="row" onSubmit={save_name}>
                    <input
                        className="input"
                        style={{"maxWidth": "360px"}}
                        autoFocus
                        value={draft}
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
                    else <h1>{c.name}</h1>}
                <div className="course-stats">
                    <span>📄 {c.note_count} notes</span>
                    <span>🧠 {c.concept_count} concepts</span>
                    <span>🎯 {pct(c.mastery)} mastery</span>
                    {<span>⏰ {c.due_count} due for review</span> if c.due_count > 0 else None}
                </div>
            </div>
            <div className="row">
                <button
                    className="btn small"
                    onClick={lambda {
                        draft = c.name;
                        renaming = True;
                    }}
                >Rename</button>
                <button className="btn small danger" onClick={remove_course}>Delete</button>
            </div>
        </div>
        <nav className="tabs">
            {[
                <Link
                    key={t[0]}
                    to={"/course/" + id + "/" + t[0]}
                    className={"tab active" if t[0] == tab else "tab"}
                >{t[1]}</Link>
                for t in TABS
            ]}
        </nav>
        {body}
    </div>;
}
