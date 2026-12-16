impl page(id: str, tab: str) -> JsxPage {
    return <CoursePage key={id} id={id} tab={tab} />;
}

impl CoursePage(id: str, tab: str) -> JsxElement {
    has course: CourseCard | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            opened: CourseCard = await open_course(id);
            course = opened;
            document.title = f"{opened.name} · StudyGraph";
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        await load();
    }

    if course is None {
        return <div className="tab-body">
            {(
                <><Problem message={problem} onRetry={load} /><Link to="/">All courses</Link></>
                    if problem != ""
                    else <Busy label="Opening the course" />
            )}
        </div>;
    }
    return <div className="course">
        <header className="course-head">
            <CourseTitle course={course} onRenamed={lambda (c: CourseCard) { course = c; }} />
            <nav className="tabs" aria-label="Course sections">
                {[
                    <Link
                        key={name}
                        to={f"/course/{id}/{name}"}
                        className={"tab here" if tab == name else "tab"}
                        aria-current={"page" if tab == name else None}
                    ><Icon name={icon} />{label}</Link>
                    for (name, icon, label) in TABS
                ]}
            </nav>
        </header>
        {<NotesTab course_id={id} /> if tab == "notes" else None}
        {<MapTab course_id={id} /> if tab == "map" else None}
        {<QuizTab course_id={id} /> if tab == "quiz" else None}
        {<TutorTab course_id={id} /> if tab == "tutor" else None}
        {<ProgressTab course_id={id} /> if tab == "progress" else None}
    </div>;
}
