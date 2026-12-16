impl CourseScreen(courseId: str, tab: str) -> JsxElement {
    has course: CourseView | None = None;
    has error: str = "";
    has renaming: bool = False;
    has draft: str = "";
    has listener: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got = await get_course(courseId);
            course = got;
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def save_name(e: any) {
        e.preventDefault();
        try {
            got = await rename_course(courseId, draft);
            course = got;
            renaming = False;
            announce("studygraph:courses");
        } except RemoteError as err {
            window.alert(err.detail);
        }
    }

    async def remove_course {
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
            await delete_course(courseId);
            announce("studygraph:courses");
            navigate("/");
        } except RemoteError as err {
            window.alert(err.detail);
        }
    }

    can with entry {
        listener.current = lambda (e: any) { asyncio.create_task(load()); };
        window.addEventListener("studygraph:courses", listener.current);
        asyncio.create_task(load());
    }

    can with exit {
        window.removeEventListener("studygraph:courses", listener.current);
    }

    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { asyncio.create_task(load()); }}
            title="Could not open this course."
        />;
    }
    if course is None {
        return <Spinner label="Opening course…" />;
    }
    tabs = [
        ("notes", "📄", "Notes"),
        ("map", "🕸️", "Concept Map"),
        ("quiz", "🎯", "Quiz"),
        ("tutor", "💬", "Tutor"),
        ("progress", "📈", "Progress"),
    ];
    links = [
        <Link
            key={t[0]}
            to={f"/course/{courseId}/{t[0]}"}
            className={"tab active" if t[0] == tab else "tab"}
        ><span>{t[1]}</span>{t[2]}</Link>
        for t in tabs
    ];
    body: any = <NotesTab courseId={courseId} />;
    if tab == "map" {
        body = <MapTab courseId={courseId} />;
    } elif tab == "quiz" {
        body = <QuizTab courseId={courseId} />;
    } elif tab == "tutor" {
        body = <TutorTab courseId={courseId} />;
    } elif tab == "progress" {
        body = <ProgressTab courseId={courseId} />;
    }
    head: any = <div className="course-head">
        <h1>{course.name}</h1>
        <span className="stats">{course.notes} notes · {course.concepts} concepts · {pct(
                course.mastery
            )} mastery</span>
        <div className="actions">
            <button
                className="btn small ghost"
                onClick={lambda {
                    draft = course.name;
                    renaming = True;
                }}
            >✏️ Rename</button>
            <button className="btn small ghost danger" onClick={remove_course}>🗑 Delete</button>
        </div>
    </div>;
    if renaming {
        head = <form className="course-head" onSubmit={save_name}>
            <input
                className="input"
                style={{"maxWidth": "360px"}}
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
                autoFocus={True}
            />
            <button className="btn primary small" type="submit">Save</button>
            <button
                className="btn small"
                type="button"
                onClick={lambda { renaming = False; }}
            >Cancel</button>
        </form>;
    }
    return <div>{head}<nav className="tabs">{links}</nav>{body}</div>;
}
