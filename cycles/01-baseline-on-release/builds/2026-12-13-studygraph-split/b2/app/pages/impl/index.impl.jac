impl page -> JsxPage {
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has problem: str = "";
    has draft: str = "";
    has busy: bool = False;

    async def load {
        problem = "";
        try {
            courses = await list_courses();
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" or busy {
            return;
        }
        busy = True;
        problem = "";
        try {
            made: CourseInfo = await create_course(name);
            notify_courses();
            navigate("/course/" + made.id + "/notes");
        } except Exception as err {
            problem = err_text(err);
        }
        busy = False;
    }

    async can with entry {
        await load();
    }

    if loading {
        return <Spinner label="Loading your courses..." />;
    }
    return <div className="welcome" style={{"maxWidth": "980px" if len(courses) > 0 else "720px"}}>
        <ErrorBox message={problem} onRetry={load} />
        {<div>
            <h1>Your courses</h1>
            <p
                className="muted"
            >Pick a course to keep studying. Concepts due for review are counted on each card.</p>
            <div className="note-list" style={{"marginTop": "18px"}}>
                {[
                    <Link
                        key={c.id}
                        to={"/course/" + c.id + "/notes"}
                        className="note-card"
                        style={{"color": "inherit"}}
                    >
                        <div className="row">
                            <div className="note-kind text"><Icon name="notes" /></div>
                            <div style={{"minWidth": "0", "flex": "1"}}>
                                <div className="title">{c.name}</div>
                                <div
                                    className="muted small"
                                >{c.note_count} notes · {c.concept_count} concepts</div>
                            </div>
                        </div>
                        <Meter
                            value={c.mastery}
                            color={band_color(band(c.mastery, 1 if c.mastery > 0 else 0))}
                        />
                        <div className="row small">
                            <span className="muted">Mastery {pct(c.mastery)}</span>
                            <span className="spacer" />
                            {<span className="badge accent">{c.due_count} due</span>
                                if c.due_count > 0
                                else <span className="badge strong">All caught up</span>}
                        </div>
                    </Link>
                    for c in courses
                ]}
            </div>
        </div>
            if len(courses) > 0
            else <div>
                <h1>Welcome to StudyGraph</h1>
                <p
                    className="muted"
                >Create a course, upload your lecture notes, and StudyGraph will build a concept map, quiz you on your weak spots and answer questions from your notes.</p>
                <form className="card row" style={{"marginTop": "18px"}} onSubmit={add}>
                    <input
                        className="input"
                        placeholder="Name your first course, e.g. Biology 101"
                        aria-label="Course name"
                        value={draft}
                        maxLength={80}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    />
                    <button
                        className="btn primary"
                        type="submit"
                        disabled={busy or draft.strip() == ""}
                    ><Icon name="plus" />Create course</button>
                </form>
                <div className="how-grid">
                    <div className="card">
                        <Icon name="upload" />
                        <h4>1. Upload notes</h4>
                        <p
                            className="muted small"
                        >PDFs, text files, or photos of handwritten notes and whiteboards.</p>
                    </div>
                    <div className="card">
                        <Icon name="graph" />
                        <h4>2. Explore the map</h4>
                        <p
                            className="muted small"
                        >Key concepts are extracted and linked, coloured by how well you know them.</p>
                    </div>
                    <div className="card">
                        <Icon name="quiz" />
                        <h4>3. Quiz and ask</h4>
                        <p
                            className="muted small"
                        >Spaced-repetition quizzes and a tutor grounded in your own notes.</p>
                    </div>
                </div>
            </div>}
    </div>;
}
