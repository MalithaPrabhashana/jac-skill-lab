impl page(id: str, tab: str) -> JsxPage {
    has course: CourseView | None = None;
    has error: str = "";

    async def load {
        error = "";
        try {
            found = [c for c in await list_courses(tz()) if c.id == id];
            if len(found) == 0 {
                error = "That course does not exist, or it belongs to another account.";
                course = None;
            } else {
                course = found[0];
                document.title = f"{found[0].name} · StudyGraph";
            }
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [id] entry {
        await load();
    }

    async def rename {
        if course is None {
            return;
        }
        wanted: any = window.prompt("Rename this course", course.name);
        if not isinstance(wanted, str) or wanted.strip() == "" {
            return;
        }
        try {
            course = await rename_course(id, wanted);
            courses_changed();
        } except RemoteError as e {
            window.alert(said(e));
        }
    }

    async def drop {
        if course is None
            or not window.confirm(
                f"Delete “{course.name}” with all its notes, concepts, quizzes and chat? This "
                f"can't be undone.",
            )
        {
            return;
        }
        try {
            await delete_course(id);
            courses_changed();
            navigate("/");
        } except RemoteError as e {
            window.alert(said(e));
        }
    }

    if course is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Opening the course" />;
    }

    return <div className="course">
        <header className="course-head">
            <h1>{course.name}</h1>
            <div className="row">
                <button className="icon-btn" aria-label="Rename course" onClick={rename}>
                    <Icon name="edit" />
                </button>
                <button className="icon-btn" aria-label="Delete course" onClick={drop}>
                    <Icon name="trash" />
                </button>
            </div>
        </header>
        <nav className="tabs" aria-label="Course sections">
            {[
                <Link
                    key={slug}
                    to={f"/course/{id}/{slug}"}
                    className={"tab" + (" here" if slug == tab else "")}
                    aria-current={"page" if slug == tab else None}
                >{label}</Link>
                for (slug, label) in TABS
            ]}
        </nav>
        {<NotesTab key={id} course={id} /> if tab == "notes" else None}
        {<MapTab key={id} course={id} /> if tab == "map" else None}
        {<QuizTab key={id} course={id} /> if tab == "quiz" else None}
        {<TutorTab key={id} course={id} /> if tab == "tutor" else None}
        {<ProgressTab key={id} course={id} /> if tab == "progress" else None}
        {<Empty title="There is nothing here" text="Pick a section above." />
            if tab not in [slug for (slug, _) in TABS]
            else None}
    </div>;
}
