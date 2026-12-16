impl Sidebar(open: bool, current: str, onPick: Callable[[], None]) -> JsxElement {
    session = use_session();

    return <aside className={"side open" if open else "side"}>
        <Link to="/" className="brand" onClick={onPick}><Logo />StudyGraph</Link>
        <nav aria-label="Courses">
            <h2>Courses</h2>
            <ul>
                {[
                    <li key={c.id}>
                        <Link
                            to={f"/course/{c.id}/notes"}
                            className={"course-link here" if c.id == current else "course-link"}
                            aria-current={"page" if c.id == current else None}
                            onClick={onPick}
                        >
                            <Ring mastery={c.mastery} />
                            <span>{c.name}</span>
                            {<small title={f"{c.due} due for review"}>
                                {c.due}
                                <span className="sr"> due</span>
                            </small>
                                if c.due > 0
                                else None}
                        </Link>
                    </li>
                    for c in session.overview.courses
                ]}
            </ul>
            <NewCourse onMade={onPick} />
        </nav>
        <footer>
            <span className="who">{session.who}</span>
            <button
                type="button"
                className="quiet"
                aria-label={"Use dark mode" if session.theme == "light" else "Use light mode"}
                onClick={session.flip}
            ><Icon name={"moon" if session.theme == "light" else "sun"} /></button>
            <button type="button" className="quiet" aria-label="Log out" onClick={session.leave}>
                <Icon name="out" />
            </button>
        </footer>
    </aside>;
}

impl NewCourse(onMade: Callable[[], None]) -> JsxElement {
    has name: str = "";
    has problem: str = "";
    has busy: bool = False;
    session = use_session();

    async def add(e: any) {
        e.preventDefault();
        if not name.strip() or busy {
            return;
        }
        busy = True;
        problem = "";
        try {
            made: CourseCard = await add_course(name);
            name = "";
            await session.reload();
            onMade();
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            problem = said(err);
        }
        busy = False;
    }

    return <form className="new-course" onSubmit={add}>
        <input
            aria-label="New course name"
            placeholder="Add a course"
            maxLength={80}
            value={name}
            onInput={lambda (e: any) { name = e.target.value; }}
        />
        <button
            type="submit"
            className="button small"
            aria-label="Add course"
            disabled={busy or not name.strip()}
        ><Icon name="plus" /></button>
        {<Problem text={problem} /> if problem else None}
    </form>;
}
