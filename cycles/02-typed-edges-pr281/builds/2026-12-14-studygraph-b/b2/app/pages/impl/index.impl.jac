impl page -> JsxPage {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has draft: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            got = await list_courses();
            courses = got;
        } except RemoteError as err {
            error = err.detail;
        }
        loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        busy = True;
        try {
            made = await create_course(name);
            announce("studygraph:courses");
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    async can with entry {
        await load();
    }

    form = <form className="row" onSubmit={add} style={{"justifyContent": "center"}}>
        <input
            className="input"
            style={{"maxWidth": "320px"}}
            placeholder="Course name, e.g. Biology 101"
            value={draft}
            onInput={lambda (e: any) { draft = e.target.value; }}
        />
        <button
            className="btn primary"
            type="submit"
            disabled={busy or draft.strip() == ""}
        >Create course</button>
    </form>;

    if loading {
        return <Spinner label="Loading your courses…" />;
    }
    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { asyncio.create_task(load()); }}
            title="Could not load your courses."
        />;
    }
    if len(courses) == 0 {
        return <div>
            <div className="home-hero">
                <h1>Welcome to StudyGraph 👋</h1>
                <p className="muted">Your AI study companion: notes in, knowledge graph out.</p>
            </div>
            <EmptyState
                icon="📚"
                title="Create your first course"
                text="A course holds its own notes, concepts, quizzes and tutor chat. Start with the class you are studying for right now."
            >{form}</EmptyState>
        </div>;
    }
    cards = [
        <Link
            key={c.id}
            to={f"/course/{c.id}/notes"}
            className="card"
            style={{"textDecoration": "none", "color": "inherit"}}
        >
            <div className="row">
                <span className="course-dot" style={{"background": course_color(i)}}></span>
                <strong>{c.name}</strong>
            </div>
            <p
                className="muted small"
                style={{"margin": "0.5rem 0 0"}}
            >{c.notes} notes · {c.concepts} concepts · {pct(c.mastery)} mastery</p>
        </Link>
        for (i, c) in enumerate(courses)
    ];
    return <div>
        <div className="home-hero">
            <h1>Your courses</h1>
            <p
                className="muted"
            >Pick a course to upload notes, explore its concept map, take a quiz or ask the tutor.</p>
        </div>
        <div className="grid cols-3">{cards}</div>
        <div className="card" style={{"marginTop": "1.4rem"}}>
            <h3>Add another course</h3>
            {form}
        </div>
    </div>;
}
