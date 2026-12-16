impl tab_list -> list[list[str]] {
    return [
        ["notes", "Notes"],
        ["map", "Concept Map"],
        ["quiz", "Quiz"],
        ["tutor", "Tutor"],
        ["progress", "Progress"],
    ];
}

impl TabBody(id: str, tab: str) -> JsxElement {
    if tab == "notes" {
        return <NotesTab courseId={id} />;
    }
    if tab == "progress" {
        return <ProgressTab courseId={id} />;
    }
    if tab == "map" {
        return <ConceptMap courseId={id} />;
    }
    if tab == "quiz" {
        return <QuizTab courseId={id} />;
    }
    if tab == "tutor" {
        return <TutorTab courseId={id} />;
    }
    return <div className="card muted">This tab is not ready yet.</div>;
}

impl page(id: str, tab: str) -> JsxPage {
    has course: CourseView | None = None;
    has error: str = "";
    has renaming: bool = False;
    has draft: str = "";

    async def load {
        try {
            course = await get_course(id);
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            course = await rename_course(id, draft);
            renaming = False;
            emit("sg:courses");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def drop {
        if course is None {
            return;
        }
        if not window.confirm(
            f"Delete \"{course.name}\" with all its notes, concepts, quizzes and chat? This cannot "
            f"be undone.",
        ) {
            return;
        }
        try {
            await delete_course(id);
            emit("sg:courses");
            navigate("/");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with [id] entry {
        course = None;
        renaming = False;
        await load();
    }

    if course is None {
        return <div className="page">
            {<ErrorBox message={error} onRetry={load} />
                if error != ""
                else <Spinner label="Loading course…" />}
        </div>;
    }
    return <div className="page">
        <div className="page-head">
            {<form className="inline-form" onSubmit={save_name}>
                <input
                    autoFocus
                    value={draft}
                    maxLength={80}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button className="btn btn-primary btn-small" type="submit">Save</button>
                <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    onClick={lambda { renaming = False; }}
                >Cancel</button>
            </form>
                if renaming
                else <div className="title-row">
                    <h1>{course.name}</h1>
                    <button
                        className="btn btn-ghost btn-small"
                        onClick={lambda {
                            draft = course.name;
                            renaming = True;
                        }}
                    >Rename</button>
                    <button
                        className="btn btn-ghost btn-small danger"
                        onClick={drop}
                    >Delete</button>
                </div>}
        </div>
        {<ErrorBox message={error} /> if error != "" else None}
        <nav className="tabs" role="tablist">
            {[
                <Link
                    key={t[0]}
                    to={f"/course/{id}/{t[0]}"}
                    role="tab"
                    className={"tab" + (" active" if t[0] == tab else "")}
                >{t[1]}</Link>
                for t in tab_list()
            ]}
        </nav>
        <section className="tab-body"><TabBody id={id} tab={tab} /></section>
    </div>;
}
