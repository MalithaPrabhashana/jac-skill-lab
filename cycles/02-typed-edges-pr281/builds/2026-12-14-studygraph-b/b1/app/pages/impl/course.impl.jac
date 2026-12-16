impl page(*rest: str) -> JsxPage {
    has course: CourseView | None = None;
    has error: str = "";
    has version: int = 0;
    has renaming: bool = False;
    has draft: str = "";

    course_id = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";

    async def load {
        error = "";
        try {
            got: CourseView = await get_course(course_id);
            course = got;
        } except Exception as err {
            error = error_text(err);
        }
    }

    async can with [course_id, version] entry {
        await load();
    }

    def changed {
        version = version + 1;
    }

    def go_tab(name: str) {
        navigate("/course/" + course_id + "/" + name);
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            got: CourseView = await rename_course(course_id, draft);
            course = got;
            renaming = False;
            version = version + 1;
        } except Exception as err {
            error = error_text(err);
        }
    }

    async def remove {
        if not window.confirm(
            "Delete this course with all its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(course_id);
            navigate("/");
        } except Exception as err {
            error = error_text(err);
        }
    }

    tabs = [
        ("notes", "📝 Notes"),
        ("map", "🕸️ Concept Map"),
        ("quiz", "🎯 Quiz"),
        ("tutor", "💬 Tutor"),
        ("progress", "📈 Progress"),
    ];

    body: any = None;
    if tab == "notes" {
        body = <NotesTab courseId={course_id} onChange={changed} />;
    } elif tab == "map" {
        body = <ConceptMapTab courseId={course_id} goTab={go_tab} />;
    } elif tab == "tutor" {
        body = <TutorTab courseId={course_id} goTab={go_tab} />;
    } elif tab == "quiz" {
        body = <QuizTab courseId={course_id} goTab={go_tab} onChange={changed} />;
    } else {
        body = <ProgressTab courseId={course_id} goTab={go_tab} />;
    }

    header: any = <div className="skeleton" style={{"width": "240px", "height": "28px"}} />;
    if course is not None {
        if renaming {
            header = <form className="row" onSubmit={save_name}>
                <input
                    className="input"
                    style={{"maxWidth": "320px"}}
                    value={draft}
                    maxLength={80}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button className="btn primary sm" type="submit">Save</button>
                <button
                    className="btn ghost sm"
                    type="button"
                    onClick={lambda { renaming = False; }}
                >Cancel</button>
            </form>;
        } else {
            header = <div>
                <h1 style={{"margin": "0"}}>{course.name}</h1>
                <p
                    className="muted small"
                    style={{"margin": "0.2rem 0 0"}}
                >{course.notes} notes · {course.concepts} concepts · {course.due} due for review · mastery {percent(
                        course.mastery
                    )}</p>
            </div>;
        }
    }

    return <AppShell active={course_id} version={version}>
        <div className="course-head">
            {header}
            <span className="spacer" />
            {<div className="row">
                <button
                    className="btn ghost sm"
                    onClick={lambda {
                        draft = course.name if course is not None else "";
                        renaming = True;
                    }}
                >Rename</button>
                <button className="btn ghost sm danger" onClick={remove}>Delete</button>
            </div>
                if course is not None and not renaming
                else None}
        </div>
        <ErrorBox message={error} onRetry={load} />
        <nav className="tabs" role="tablist">
            {[
                <button
                    key={t[0]}
                    role="tab"
                    className={"tab active" if t[0] == tab else "tab"}
                    onClick={lambda { navigate("/course/" + course_id + "/" + t[0]); }}
                >{t[1]}</button>
                for t in tabs
            ]}
        </nav>
        {body if error == "" or course is not None else None}
    </AppShell>;
}
