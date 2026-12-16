impl page(id: str, tab: str) -> JsxPage {
    has course: CourseInfo | None = None;
    has loading: bool = True;
    has problem: str = "";
    has editing: bool = False;
    has draft: str = "";
    has confirming: bool = False;
    has busy: bool = False;

    async def load {
        problem = "";
        try {
            found: CourseInfo | None = None;
            for c in await list_courses() {
                if c.id == id {
                    found = c;
                }
            }
            course = found;
            if found is None {
                problem = "This course doesn't exist or isn't yours.";
            }
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def save_name(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        busy = True;
        try {
            course = await rename_course(id, name);
            editing = False;
            notify_courses();
        } except Exception as err {
            problem = err_text(err);
        }
        busy = False;
    }

    async def remove {
        busy = True;
        try {
            await delete_course(id);
            notify_courses();
            navigate("/");
        } except Exception as err {
            problem = err_text(err);
            busy = False;
        }
    }

    async def refresh {
        await load();
        notify_courses();
    }

    async can with [id] entry {
        loading = True;
        editing = False;
        confirming = False;
        await load();
    }

    if loading and course is None {
        return <Spinner label="Opening course..." />;
    }
    if course is None {
        return <div>
            <ErrorBox message={problem} onRetry={load} />
            <EmptyState
                icon="notes"
                title="Course not found"
                text="Pick another course from the sidebar, or create a new one."
            ><Link to="/" className="btn primary">Go to my courses</Link></EmptyState>
        </div>;
    }
    current = tab if tab in ["notes", "map", "quiz", "tutor", "progress"] else "notes";
    return <div>
        <div className="course-head">
            <div style={{"flex": "1", "minWidth": "240px"}}>
                {<form className="row" onSubmit={save_name}>
                    <input
                        className="input"
                        style={{"fontSize": "20px", "fontWeight": "700", "maxWidth": "420px"}}
                        value={draft}
                        maxLength={80}
                        aria-label="Course name"
                        onInput={lambda (e: any) { draft = e.target.value; }}
                        autoFocus={True}
                    />
                    <button className="btn primary" type="submit" disabled={busy}>Save</button>
                    <button
                        className="btn"
                        type="button"
                        onClick={lambda { editing = False; }}
                    >Cancel</button>
                </form>
                    if editing
                    else <h1>{course.name}</h1>}
                <div className="course-stats muted small">
                    <span>{course.note_count} notes</span>
                    <span>{course.concept_count} concepts</span>
                    <span>Mastery {pct(course.mastery)}</span>
                    {<span className="badge accent">{course.due_count} due for review</span>
                        if course.due_count > 0
                        else None}
                </div>
            </div>
            {<div className="row">
                <button
                    className="btn small"
                    onClick={lambda {
                        draft = course.name;
                        editing = True;
                    }}
                ><Icon name="edit" size={14} />Rename</button>
                <button className="btn small danger" onClick={lambda { confirming = True; }}><Icon
                        name="trash"
                        size={14}
                    />Delete</button>
            </div>
                if not editing
                else None}
        </div>
        <ErrorBox message={problem} onRetry={load} />
        <nav className="tabs" aria-label="Course sections">
            {[
                <Link
                    key={t[0]}
                    to={"/course/" + id + "/" + t[0]}
                    className={"tab active" if current == t[0] else "tab"}
                ><Icon name={t[2]} size={16} />{t[1]}</Link>
                for t in TABS
            ]}
        </nav>
        {<NotesTab key={id} courseId={id} onChanged={refresh} /> if current == "notes" else None}
        {<MapTab key={id} courseId={id} /> if current == "map" else None}
        {<QuizTab key={id} courseId={id} onChanged={refresh} /> if current == "quiz" else None}
        {<TutorTab key={id} courseId={id} courseName={course.name} />
            if current == "tutor"
            else None}
        {<ProgressTab key={id} courseId={id} /> if current == "progress" else None}
        {<Modal title="Delete this course?" onClose={lambda { confirming = False; }}>
            <p>This permanently deletes <strong>
                    {course.name}
                </strong> with all of its notes, concepts, quiz history and tutor chat.</p>
            <div className="row" style={{"justifyContent": "flex-end"}}>
                <button className="btn" onClick={lambda { confirming = False; }}>Cancel</button>
                <button
                    className="btn primary"
                    style={{"background": "var(--danger)", "borderColor": "var(--danger)"}}
                    disabled={busy}
                    onClick={remove}
                >Delete course</button>
            </div>
        </Modal>
            if confirming
            else None}
    </div>;
}
