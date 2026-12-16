impl CourseScreen(course_id: str, tab: str, onChanged: Callable[[], any]) -> JsxElement {
    has course: CourseView | None = None;
    has error: str = "";
    has renaming: bool = False;
    has draft: str = "";
    has bump: int = 0;

    async def load {
        error = "";
        try {
            got: CourseView = await get_course(course_id);
            course = got;
        } except Exception as e {
            error = message_of(e);
        }
    }

    async can with [course_id, bump] entry {
        await load();
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            got: CourseView = await rename_course(course_id, draft);
            course = got;
            renaming = False;
            onChanged();
        } except Exception as err {
            error = message_of(err);
        }
    }

    async def remove_course {
        if not window.confirm(
            "Delete this course and all of its notes, concepts, quizzes and chat? This cannot be "
            "undone.",
        ) {
            return;
        }
        try {
            await delete_course(course_id);
            onChanged();
            navigate("/");
        } except Exception as err {
            error = message_of(err);
        }
    }

    def changed {
        bump = bump + 1;
        onChanged();
    }

    if error != "" and course is None {
        return <div className="page"><ErrorBox message={error} onRetry={lambda { load() }} /></div>;
    }
    if course is None {
        return <div className="page"><Spinner label="Loading course…" /></div>;
    }

    body: any = None;
    if tab == "notes" {
        body = <NotesTab course_id={course_id} onChanged={lambda { changed(); }} />;
    } elif tab == "map" {
        body = <MapTab course_id={course_id} onChanged={lambda { changed(); }} />;
    } elif tab == "progress" {
        body = <ProgressTab course_id={course_id} />;
    } elif tab == "tutor" {
        body = <TutorTab course_id={course_id} />;
    } elif tab == "quiz" {
        body = <QuizTab course_id={course_id} onChanged={lambda { changed(); }} />;
    } else {
        body = <EmptyState
            icon="🚧"
            title="Coming soon"
            text="This part of StudyGraph is being built."
        />;
    }

    return <div className="page">
        <div className="course-head">
            {<form className="rename" onSubmit={save_name}>
                <input
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    maxLength={80}
                    aria-label="Course name"
                />
                <button className="btn btn-primary btn-small" type="submit">Save</button>
                <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    onClick={lambda { renaming = False; }}
                >Cancel</button>
            </form>
                if renaming
                else <h1 className="course-title">{course.name}</h1>}
            <div className="course-stats">
                <span>{count(course.note_count, "note")}</span>
                <span>{count(course.concept_count, "concept")}</span>
                <span>{course.due_count} due</span>
                <span>{int(course.mastery * 100)}% mastery</span>
            </div>
            <div className="course-actions">
                <button
                    className="btn btn-ghost btn-small"
                    onClick={lambda {
                        draft = course.name;
                        renaming = True;
                    }}
                >Rename</button>
                <button
                    className="btn btn-ghost btn-small danger"
                    onClick={remove_course}
                >Delete</button>
            </div>
        </div>
        {<ErrorBox message={error} /> if error != "" else None}
        <nav className="tabs" role="tablist">
            {[
                <Link
                    key={t[0]}
                    role="tab"
                    to={"/course/" + course_id + "/" + t[0]}
                    className={"tab" + (" on" if t[0] == tab else "")}
                >{t[1]}</Link>
                for t in TABS
            ]}
        </nav>
        <section className="tab-body">{body}</section>
    </div>;
}
