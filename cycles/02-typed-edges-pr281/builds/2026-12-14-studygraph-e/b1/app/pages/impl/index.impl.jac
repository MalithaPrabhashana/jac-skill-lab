impl page -> JsxPage {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has problem: str = "";
    has draft: str = "";
    has busy: bool = False;
    has tries: int = 0;

    async can with [tries] entry {
        loading = True;
        try {
            got = await list_courses();
            courses = got;
            problem = "";
        } except RemoteError as err {
            problem = error_text(err);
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
        problem = "";
        try {
            made: CourseView = await create_course(name);
            window.dispatchEvent(new(CustomEvent, "sg-courses"));
            navigate(f"/course/{made.id}/notes");
        } except RemoteError as err {
            problem = error_text(err);
        }
        busy = False;
    }

    form = <form className="row wrap" style={{"justifyContent": "center"}} onSubmit={add}>
        <input
            className="input"
            style={{"maxWidth": "300px"}}
            placeholder="Course name, e.g. Biology 101"
            value={draft}
            onInput={lambda (e: any) { draft = e.target.value; }}
        />
        <button className="btn primary" type="submit" disabled={busy or draft.strip() == ""}>{<span
                className="spinner"
            ></span>
                if busy
                else None}Create course
        </button>
    </form>;

    if loading and len(courses) == 0 {
        return <Spinner label="Loading your courses..." />;
    }
    if problem != "" and len(courses) == 0 {
        return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
    }
    if len(courses) == 0 {
        return <EmptyState
            icon="📚"
            title="Welcome to StudyGraph"
            text="Create your first course, then upload your lecture notes. We'll map the key concepts, quiz you on your weak spots and answer questions from your own notes."
        >{form}</EmptyState>;
    }
    return <div className="stack">
        <div>
            <h1>Your courses</h1>
            <p className="muted">Pick a course to study, or start a new one.</p>
        </div>
        <ErrorBox message={problem} />
        <div className="course-cards">
            {[
                <Link key={c.id} to={f"/course/{c.id}/notes"} className="card course-card">
                    <div className="row">
                        <span
                            className="course-dot"
                            style={{"background": band_color(mastery_band(c.mastery, 1 if c.mastery > 0.0 else 0))}}
                        ></span>
                        <h3 style={{"margin": "0"}}>{c.name}</h3>
                    </div>
                    <p
                        className="small muted"
                        style={{"margin": "0.5rem 0 0"}}
                    >{c.note_count} notes · {c.concept_count} concepts</p>
                    <p className="small muted" style={{"margin": "0"}}>Mastery {percent(
                            c.mastery
                        )}{f" · {c.due_count} due" if c.due_count > 0 else ""}</p>
                </Link>
                for c in courses
            ]}
        </div>
        <div className="card stack"><h3>New course</h3>{form}</div>
    </div>;
}
