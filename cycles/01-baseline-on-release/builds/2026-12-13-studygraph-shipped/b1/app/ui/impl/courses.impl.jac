impl NewCourse -> JsxElement {
    has name: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        busy = True;
        problem = "";
        try {
            made: CourseCard = await create_course(name);
            name = "";
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            problem = told(err);
        }
        busy = False;
    }

    return <form className="new-course" onSubmit={submit}>
        <input
            value={name}
            onInput={lambda (e: any) { name = e.target.value; }}
            placeholder="New course, e.g. Biology 101"
            aria-label="New course name"
            maxLength={80}
            required
        />
        <button type="submit" className="primary" disabled={busy}><Icon name="plus" />Add</button>
        {<Problem message={problem} /> if problem != "" else None}
    </form>;
}

impl CourseTitle(course: CourseCard, onRenamed: Callable[[CourseCard], None]) -> JsxElement {
    has renaming: bool = False;
    has deleting: bool = False;
    has name: str = course.name;
    has problem: str = "";

    async def rename(e: any) {
        e.preventDefault();
        problem = "";
        try {
            changed: CourseCard = await rename_course(course.id, name);
            renaming = False;
            onRenamed(changed);
            courses_changed();
        } except RemoteError as err {
            problem = told(err);
        }
    }

    async def drop {
        await delete_course(course.id);
        navigate("/");
    }

    return <div className="course-title">
        <h1>{course.name}</h1>
        <button
            className="quiet square"
            aria-label="Rename course"
            onClick={lambda {
                name = course.name;
                renaming = True;
            }}
        ><Icon name="pencil" /></button>
        <button
            className="quiet square"
            aria-label="Delete course"
            onClick={lambda { deleting = True; }}
        ><Icon name="trash" /></button>
        {(
            <Dialog title="Rename course" onClose={lambda { renaming = False; }}>
                <form onSubmit={rename}>
                    <label>Course name<input
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                            maxLength={80}
                            required
                        /></label>
                    {<Problem message={problem} /> if problem != "" else None}
                    <div className="actions">
                        <button type="submit" className="primary">Save name</button>
                    </div>
                </form>
            </Dialog>
                if renaming
                else None
        )}
        {(
            <Confirm
                title={f"Delete {course.name}?"}
                text="Its notes, concepts, quizzes and tutor chat go with it. This can't be undone."
                action="Delete course"
                onConfirm={drop}
                onClose={lambda { deleting = False; }}
            />
                if deleting
                else None
        )}
    </div>;
}
