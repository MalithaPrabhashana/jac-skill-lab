impl page(id: str, tab: str) -> JsxPage {
    session = use_session();
    found = [c for c in session.overview.courses if c.id == id];

    if not found {
        return <Empty
            title="This course isn't here"
            text="It may have been deleted, or it belongs to another account."
        ><Link className="button" to="/">See your courses</Link></Empty>;
    }
    return <Workspace key={id} course={found[0]} tab={tab} />;
}

impl Workspace(course: CourseCard, tab: str) -> JsxElement {
    has version: int = 0;
    has opened: str = "";
    has asking: str = "";
    session = use_session();

    async def changed {
        version = version + 1;
        await session.reload();
    }

    async def erase {
        await delete_course(course.id);
        await session.reload();
        navigate("/");
    }

    desk = use_desk(course.id, changed);

    def look(id: str) {
        opened = id;
    }

    return <div className="page">
        <header className="page-head course-head">
            <div>
                <h1>{course.name}</h1>
                <p>
                    {f"{plural(course.concepts, 'concept')}, {percent(course.mastery)} mastery, "
                        f"{course.due} due"
                        if course.concepts
                        else "No concepts yet"}
                </p>
            </div>
            <div className="head-actions">
                <button
                    type="button"
                    className="quiet"
                    aria-label="Rename course"
                    onClick={lambda { asking = "rename"; }}
                ><Icon name="pen" /></button>
                <button
                    type="button"
                    className="quiet"
                    aria-label="Delete course"
                    onClick={lambda { asking = "delete"; }}
                ><Icon name="trash" /></button>
            </div>
        </header>
        <nav className="tabs" aria-label="Course sections">
            {[
                <Link
                    key={key}
                    to={f"/course/{course.id}/{key}"}
                    className={"tab here" if key == tab else "tab"}
                    aria-current={"page" if key == tab else None}
                >{name}</Link>
                for (key, name) in TABS
            ]}
        </nav>
        {
            if tab == "map" {
                <MapTab course_id={course.id} version={version} onOpen={look} />
            } elif tab == "quiz" {
                <QuizTab
                    course_id={course.id}
                    version={len(desk.notes or [])}
                    onChange={session.reload}
                />
            } elif tab == "tutor" {
                <TutorTab
                    course_id={course.id}
                    readable={bool([n for n in (desk.notes or []) if n.status == NoteStatus.READY])}
                    onOpen={look}
                />
            } elif tab == "progress" {
                <ProgressTab course_id={course.id} version={version} />
            } else {
                <NotesTab desk={desk} onOpen={look} />
            }
        }
        {<NoteSheet
            key={opened}
            course_id={course.id}
            note_id={opened}
            onClose={lambda { opened = ""; }}
        />
            if opened
            else None}
        {<RenameSheet course={course} onClose={lambda { asking = ""; }} />
            if asking == "rename"
            else None}
        {<Confirm
            title={f"Delete {course.name}?"}
            text="Its notes, concepts, quizzes and chat are deleted for good."
            action="Delete course"
            onYes={erase}
            onClose={lambda { asking = ""; }}
        />
            if asking == "delete"
            else None}
    </div>;
}

impl RenameSheet(course: CourseCard, onClose: Callable[[], None]) -> JsxElement {
    has name: str = course.name;
    has problem: str = "";
    session = use_session();

    async def save(e: any) {
        e.preventDefault();
        problem = "";
        try {
            await rename_course(course.id, name);
            await session.reload();
            onClose();
        } except RemoteError as err {
            problem = said(err);
        }
    }

    return <Sheet title="Rename course" onClose={onClose}>
        <form className="stack" onSubmit={save}>
            <label>Name<input
                    value={name}
                    maxLength={80}
                    required
                    onInput={lambda (e: any) { name = e.target.value; }}
                /></label>
            {<Problem text={problem} /> if problem else None}
            <div className="actions">
                <button
                    type="submit"
                    className="button"
                    disabled={not name.strip()}
                >Save name</button>
            </div>
        </form>
    </Sheet>;
}
